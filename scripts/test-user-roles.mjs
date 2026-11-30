/**
 * Kiểm thử quy tắc phân quyền trên API đang chạy ở máy cục bộ.
 *
 * CHỈ chạy với CSDL dùng một lần: script tạo, khoá và xoá tài khoản.
 * Yêu cầu CSDL chưa có quản trị viên nào, và API chạy với ADMIN_SETUP_SECRET.
 *
 *   API_URL=http://localhost:4000/api/v1 ADMIN_SETUP_SECRET=... \
 *   DB_CONTAINER=<container postgres dùng một lần> node scripts/test-user-roles.mjs
 *
 * DB_CONTAINER (tuỳ chọn) dùng để chèn đơn hàng mẫu bằng `docker exec psql`,
 * nhằm kiểm tra tài khoản có lịch sử không bị xoá cứng.
 */
import { execFileSync } from 'node:child_process';
import { randomBytes, randomUUID } from 'node:crypto';

const API = process.env.API_URL ?? 'http://localhost:4000/api/v1';
const SECRET = process.env.ADMIN_SETUP_SECRET;
const DB_CONTAINER = process.env.DB_CONTAINER;

if (!['localhost', '127.0.0.1'].includes(new URL(API).hostname)) {
  throw new Error('Chỉ được chạy với API trên máy cục bộ.');
}
if (!SECRET) throw new Error('Thiếu ADMIN_SETUP_SECRET.');

const PASSWORD = `T-${randomBytes(12).toString('hex')}`;
const run = randomBytes(3).toString('hex');
const mail = (name) => `${name}-${run}@example.test`;

let passed = 0;
const failures = [];
function check(name, condition, detail) {
  if (condition) {
    passed += 1;
    console.log(`  ok    ${name}`);
  } else {
    failures.push(name);
    console.log(`  FAIL  ${name}${detail ? ` -> ${detail}` : ''}`);
  }
}

async function api(method, path, { token, body } = {}) {
  for (;;) {
    const res = await fetch(`${API}${path}`, {
      method,
      headers: {
        'Content-Type': 'application/json',
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    // Đăng nhập bị giới hạn tần suất: chờ hết cửa sổ rồi thử lại.
    if (res.status === 429) {
      console.log('  ...   429, chờ 61 giây');
      await new Promise((r) => setTimeout(r, 61_000));
      continue;
    }
    const json = await res.json().catch(() => null);
    return { status: res.status, body: json, data: json?.data };
  }
}

async function expectStatus(name, expected, method, path, options) {
  const res = await api(method, path, options);
  check(
    name,
    res.status === expected,
    `HTTP ${res.status} ${res.body?.message ?? ''}`,
  );
  return res;
}

const login = (email, password = PASSWORD) =>
  api('POST', '/auth/login', { body: { email, password } });

function sql(statement) {
  execFileSync(
    'docker',
    ['exec', DB_CONTAINER, 'psql', '-U', 'test', '-d', 'roles_test', '-v',
      'ON_ERROR_STOP=1', '-c', statement],
    { stdio: 'pipe' },
  );
}

async function testCustomRoles(adminToken) {
  console.log('\nVai trò tự tạo và quyền được tick');
  const create = (body, token = adminToken) => ({ token, body });
  await expectStatus('từ chối quyền không tồn tại', 400, 'POST', '/roles',
    create({ name: `Sai ${run}`, permissions: ['users.manage'] }));
  await expectStatus('từ chối vai trò không có quyền', 400, 'POST', '/roles',
    create({ name: `Rỗng ${run}`, permissions: [] }));
  const role = await expectStatus('tạo vai trò', 201, 'POST', '/roles',
    create({ name: `Thu ngân ${run}`, permissions: ['orders.approve'] }));
  check('quyền duyệt tự kèm quyền xem đơn',
    role.data?.permissions?.includes('orders.view'), JSON.stringify(role.data));
  await expectStatus('trùng tên vai trò', 409, 'POST', '/roles',
    create({ name: `thu ngân ${run}`, permissions: ['orders.view'] }));
  await expectStatus('khách hàng không nhận vai trò nhân viên', 400, 'POST',
    '/users', create({ email: mail('bad-role'), password: PASSWORD,
      fullName: 'Sai vai trò', role: 'customer', staffRoleId: role.data.id }));
  const made = await expectStatus('tạo nhân viên gán vai trò', 201, 'POST',
    '/users', create({ email: mail('cashier'), password: PASSWORD,
      fullName: 'Thu ngân thử', role: 'staff', staffRoleId: role.data.id }));
  const login = await api('POST', '/auth/login', {
    body: { email: mail('cashier'), password: PASSWORD },
  });
  const token = login.data?.accessToken;
  check('đăng nhập trả về đúng quyền',
    login.data?.user?.permissions?.join() === 'orders.view,orders.approve',
    JSON.stringify(login.data?.user?.permissions));
  await expectStatus('được xem thống kê đơn', 200, 'GET', '/orders/stats', { token });
  for (const path of ['/invoices', '/inventory', '/payments', '/dashboard/stats', '/vouchers', '/users']) {
    await expectStatus(`không được mở ${path}`, 403, 'GET', path, { token });
  }
  await expectStatus('không được huỷ hàng loạt', 403, 'PATCH', '/orders/bulk',
    { token, body: { action: 'cancel', ids: [randomUUID()] } });
  await expectStatus('không được huỷ qua đổi trạng thái', 403, 'PATCH',
    `/orders/${randomUUID()}/status`, { token, body: { status: 'cancelled' } });
  await expectStatus('nhân viên không quản lý được vai trò', 403, 'GET', '/roles', { token });
  await expectStatus('tick thêm quyền hoá đơn', 200, 'PATCH', `/roles/${role.data.id}`,
    create({ name: `Thu ngân ${run}`, permissions: ['orders.view', 'invoices.view'] }));
  await expectStatus('quyền mới có hiệu lực ngay', 200, 'GET', '/invoices', { token });
  await expectStatus('không xoá vai trò đang dùng', 409, 'DELETE',
    `/roles/${role.data.id}`, { token: adminToken });
  await expectStatus('bỏ vai trò riêng', 200, 'PATCH', `/users/${made.data.id}`,
    create({ staffRoleId: null }));
  await expectStatus('trở lại toàn quyền bán hàng', 200, 'GET', '/inventory', { token });
  await expectStatus('xoá vai trò không còn dùng', 200, 'DELETE',
    `/roles/${role.data.id}`, { token: adminToken });
}

console.log('Chuẩn bị tài khoản');
const boot = await api('POST', '/auth/make-admin', {
  body: {
    email: mail('admin1'),
    secret: SECRET,
    password: PASSWORD,
    fullName: 'Admin Một',
  },
});
check('tạo quản trị viên đầu tiên', boot.status === 201, `HTTP ${boot.status}`);
const admin1 = (await login(mail('admin1'))).data;
const A = admin1.accessToken;

async function createUser(name, role) {
  const res = await api('POST', '/users', {
    token: A,
    body: { email: mail(name), password: PASSWORD, fullName: `Test ${name}`, role },
  });
  check(`admin tạo ${role} "${name}"`, res.status === 201, res.body?.message);
  check(`phản hồi không lộ mật khẩu (${name})`, !('password' in (res.data ?? {})));
  return res.data;
}

const admin2 = await createUser('admin2', 'admin');
const staff = await createUser('staff', 'staff');
const customer = await createUser('customer', 'customer');
const buyer = await createUser('buyer', 'customer');
const staffSession = (await login(mail('staff'))).data;
const customerSession = (await login(mail('customer'))).data;
const S = staffSession.accessToken;
const C = customerSession.accessToken;

console.log('\nKiểm tra dữ liệu đầu vào');
const base = { password: PASSWORD, fullName: 'Hợp Lệ' };
await expectStatus('email trùng (khác hoa thường) bị từ chối', 409, 'POST', '/users',
  { token: A, body: { ...base, email: mail('staff').toUpperCase() } });
await expectStatus('email sai định dạng', 400, 'POST', '/users',
  { token: A, body: { ...base, email: 'khong-phai-email' } });
await expectStatus('mật khẩu ngắn', 400, 'POST', '/users',
  { token: A, body: { ...base, email: mail('x1'), password: '1234567' } });
await expectStatus('vai trò không tồn tại', 400, 'POST', '/users',
  { token: A, body: { ...base, email: mail('x2'), role: 'root' } });
await expectStatus('họ tên toàn khoảng trắng', 400, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { fullName: '    ' } });
await expectStatus('role = null bị từ chối', 400, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { role: null } });
await expectStatus('isActive = null bị từ chối', 400, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { isActive: null } });
await expectStatus('trường lạ bị từ chối', 400, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { createdAt: '2000-01-01' } });
await expectStatus('đổi email thành email đã dùng', 409, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { email: mail('staff') } });
await expectStatus('sửa người dùng không tồn tại', 404, 'PATCH', `/users/${randomUUID()}`,
  { token: A, body: { fullName: 'Không Có' } });
const edited = await api('PATCH', `/users/${customer.id}`, {
  token: A,
  body: { fullName: '  Khách Đã Sửa ', phone: '0900000000' },
});
check('sửa họ tên và số điện thoại',
  edited.data?.fullName === 'Khách Đã Sửa' && edited.data?.phone === '0900000000');
const cleared = await api('PATCH', `/users/${customer.id}`, { token: A, body: { phone: '' } });
check('xoá số điện thoại bằng chuỗi rỗng', cleared.data?.phone === null);

console.log('\nQuyền quản lý người dùng và cài đặt');
for (const [who, token, status] of [['staff', S, 403], ['customer', C, 403], ['khách vãng lai', undefined, 401]]) {
  await expectStatus(`${who} không tạo được người dùng`, status, 'POST', '/users',
    { token, body: { ...base, email: mail('hack'), role: 'admin' } });
  await expectStatus(`${who} không sửa / đổi vai trò được`, status, 'PATCH', `/users/${customer.id}`,
    { token, body: { role: 'admin' } });
  await expectStatus(`${who} không xoá được người dùng`, status, 'DELETE', `/users/${customer.id}`,
    { token });
  await expectStatus(`${who} không đọc được cài đặt`, status, 'GET', '/settings', { token });
  await expectStatus(`${who} không sửa được cài đặt`, status, 'PUT', '/settings',
    { token, body: { key: 'store_name', value: 'x' } });
}
await expectStatus('admin đọc được cài đặt', 200, 'GET', '/settings', { token: A });
await expectStatus('khách hàng không xem được danh sách người dùng', 403, 'GET', '/users', { token: C });
await expectStatus('không tự nâng quyền qua hồ sơ cá nhân', 400, 'PATCH', '/auth/profile',
  { token: S, body: { role: 'admin' } });

console.log('\nNhân viên chỉ đọc được khách hàng');
for (const query of ['', '?role=admin', '?role=staff', `?search=${run}&limit=100`]) {
  const res = await api('GET', `/users${query}`, { token: S });
  check(`GET /users${query} chỉ trả khách hàng`,
    res.status === 200 && res.data.length > 0 && res.data.every((u) => u.role === 'customer'));
}
await expectStatus('staff không xem được hồ sơ admin', 404, 'GET', `/users/${admin2.id}`, { token: S });
await expectStatus('staff xem được hồ sơ khách', 200, 'GET', `/users/${customer.id}`, { token: S });
const staffStats = await api('GET', '/users/stats?role=admin', { token: S });
const customerStats = await api('GET', '/users/stats?role=customer', { token: A });
check('thống kê của staff chỉ tính khách hàng',
  staffStats.data?.total === customerStats.data?.total);
const adminList = await api('GET', `/users?role=admin&search=${run}`, { token: A });
check('admin lọc được theo vai trò', adminList.data?.length === 2);

console.log('\nStaff thêm, sửa, xoá sản phẩm');
const product = await api('POST', '/products', {
  token: S,
  body: { name: `SP ${run}`, slug: `sp-${run}`, price: 100000 },
});
check('staff thêm sản phẩm', product.status === 201, product.body?.message);
if (product.data?.id) {
  await expectStatus('staff sửa sản phẩm', 200, 'PATCH', `/products/${product.data.id}`,
    { token: S, body: { name: `SP sửa ${run}` } });
  await expectStatus('customer không xoá được sản phẩm', 403, 'DELETE',
    `/products/${product.data.id}`, { token: C });
  await expectStatus('staff xoá sản phẩm', 200, 'DELETE', `/products/${product.data.id}`,
    { token: S });
}

console.log('\nAdmin không tự khoá, hạ quyền, xoá mình');
for (const [name, method, body] of [
  ['tự hạ quyền', 'PATCH', { role: 'staff' }],
  ['tự khoá', 'PATCH', { isActive: false }],
  ['tự đặt lại mật khẩu', 'PATCH', { password: `${PASSWORD}x` }],
  ['tự xoá', 'DELETE', undefined],
]) {
  await expectStatus(`${name} bị từ chối`, 400, method, `/users/${admin1.user.id}`, { token: A, body });
}
await expectStatus('admin vẫn sửa được tên của mình', 200, 'PATCH', `/users/${admin1.user.id}`,
  { token: A, body: { fullName: 'Admin Một', role: 'admin', isActive: true } });

console.log('\nHai admin hạ quyền lẫn nhau cùng lúc');
const A2 = (await login(mail('admin2'))).data.accessToken;
const race = await Promise.all([
  api('PATCH', `/users/${admin2.id}`, { token: A, body: { role: 'staff' } }),
  api('PATCH', `/users/${admin1.user.id}`, { token: A2, body: { role: 'staff' } }),
]);
check('chỉ một yêu cầu thành công', race.filter((r) => r.status === 200).length === 1,
  race.map((r) => r.status).join(','));
const survivor = race[0].status === 200 ? A : A2;
const loserId = race[0].status === 200 ? admin2.id : admin1.user.id;
const admins = await api('GET', `/users?role=admin&isActive=true&search=${run}`, { token: survivor });
check('còn đúng một quản trị viên hoạt động', admins.data?.length === 1);
await expectStatus('admin bị hạ quyền mất quyền ngay với token cũ', 403, 'GET', '/settings',
  { token: race[0].status === 200 ? A2 : A });
// Khôi phục hai admin; đăng nhập lại không cần thiết vì token cũ đọc vai trò từ CSDL.
await expectStatus('nâng lại quyền admin', 200, 'PATCH', `/users/${loserId}`,
  { token: survivor, body: { role: 'admin' } });

console.log('\nĐổi vai trò có hiệu lực với token đang dùng');
await expectStatus('staff gọi được API bán hàng', 200, 'GET', '/orders/stats', { token: S });
await expectStatus('hạ staff xuống customer', 200, 'PATCH', `/users/${staff.id}`,
  { token: A, body: { role: 'customer' } });
await expectStatus('token cũ mất quyền bán hàng ngay', 403, 'GET', '/orders/stats', { token: S });
await expectStatus('refresh token cũ bị thu hồi', 401, 'POST', '/auth/refresh',
  { body: { refreshToken: staffSession.refreshToken } });
await expectStatus('nâng lên staff', 200, 'PATCH', `/users/${staff.id}`,
  { token: A, body: { role: 'staff' } });
await expectStatus('token đang dùng có quyền mới ngay', 200, 'GET', '/orders/stats', { token: S });

console.log('\nKhoá, mở khoá, đặt lại mật khẩu');
await expectStatus('khoá khách hàng', 200, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { isActive: false } });
await expectStatus('access token bị chặn ngay', 401, 'GET', '/auth/profile', { token: C });
await expectStatus('refresh token bị chặn', 401, 'POST', '/auth/refresh',
  { body: { refreshToken: customerSession.refreshToken } });
check('không đăng nhập được khi bị khoá', (await login(mail('customer'))).status === 401);
await expectStatus('mở khoá', 200, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { isActive: true } });
await expectStatus('refresh token cũ không sống lại sau khi mở khoá', 401, 'POST', '/auth/refresh',
  { body: { refreshToken: customerSession.refreshToken } });
const again = await login(mail('customer'));
check('đăng nhập lại được sau khi mở khoá', again.status === 201 || again.status === 200);
await expectStatus('admin đặt lại mật khẩu', 200, 'PATCH', `/users/${customer.id}`,
  { token: A, body: { password: `${PASSWORD}-moi` } });
await expectStatus('đặt lại mật khẩu thu hồi phiên', 401, 'POST', '/auth/refresh',
  { body: { refreshToken: again.data.refreshToken } });
const renewed = await login(mail('customer'), `${PASSWORD}-moi`);
check('đăng nhập được bằng mật khẩu mới', !!renewed.data?.accessToken);

console.log('\nXoá người dùng');
const removed = await api('DELETE', `/users/${customer.id}`, { token: A });
check('tài khoản không có lịch sử bị xoá hẳn', removed.data?.mode === 'deleted', removed.body?.message);
await expectStatus('không còn trong CSDL', 404, 'GET', `/users/${customer.id}`, { token: A });
await expectStatus('token của người đã xoá bị chặn', 401, 'GET', '/auth/profile',
  { token: renewed.data?.accessToken });
await expectStatus('refresh của người đã xoá bị chặn', 401, 'POST', '/auth/refresh',
  { body: { refreshToken: renewed.data?.refreshToken } });

if (DB_CONTAINER) {
  sql(`insert into orders (id, order_number, user_id, subtotal, total)
       values ('${randomUUID()}', 'TEST-${run}', '${buyer.id}', 1000, 1000)`);
  const kept = await api('DELETE', `/users/${buyer.id}`, { token: A });
  check('tài khoản có đơn hàng chỉ bị vô hiệu hoá',
    kept.data?.mode === 'deactivated' && kept.data?.history?.orders === 1, kept.body?.message);
  const still = await api('GET', `/users/${buyer.id}`, { token: A });
  check('hồ sơ được giữ lại và đã khoá', still.status === 200 && still.data?.isActive === false);
  check('tài khoản vô hiệu hoá không đăng nhập được', (await login(mail('buyer'))).status === 401);
} else {
  console.log('  skip  thiếu DB_CONTAINER: không kiểm tra tài khoản có đơn hàng');
}

await testCustomRoles(A);

console.log(`\n${passed} đạt, ${failures.length} lỗi`);
if (failures.length) {
  console.log(failures.map((f) => ` - ${f}`).join('\n'));
  process.exit(1);
}
