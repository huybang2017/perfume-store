/** Chuỗi giao diện cho quản lý người dùng và phân khu quản trị / bán hàng. */
export const viUsers = {
  roles: {
    admin: 'Quản trị viên',
    staff: 'Nhân viên bán hàng',
    customer: 'Khách hàng',
  },
  areas: {
    admin: 'Quản trị hệ thống',
    staff: 'Bán hàng & kho',
    toAdmin: 'Sang khu quản trị',
    toStaff: 'Sang khu bán hàng',
  },
  menu: {
    dashboard: 'Tổng quan',
    users: 'Người dùng & phân quyền',
    settings: 'Cài đặt',
    products: 'Sản phẩm',
    variants: 'Biến thể',
    categories: 'Danh mục',
    brands: 'Thương hiệu',
    inventory: 'Kho hàng',
    orders: 'Đơn hàng',
    invoices: 'Hoá đơn',
    payments: 'Thanh toán',
    customers: 'Khách hàng',
    reviews: 'Đánh giá',
    vouchers: 'Mã giảm giá',
    chat: 'Hỗ trợ trực tuyến',
  },
  invoices: {
    title: 'Hoá đơn',
    pending: 'Trang hoá đơn đang được phát triển và chưa được ghép vào bản này.',
  },
  customers: {
    readOnly:
      'Bạn đang xem danh sách khách hàng. Việc thêm, sửa và khoá tài khoản do quản trị viên thực hiện.',
  },
  page: {
    title: 'Người dùng & phân quyền',
    description:
      'Thêm, sửa, khoá, xoá tài khoản và gán vai trò. Chỉ quản trị viên được thao tác.',
    deleteNote:
      'Tài khoản đã có đơn hàng, đánh giá hoặc tin nhắn sẽ không bị xoá mà chỉ bị vô hiệu hoá (khoá) để giữ lịch sử.',
    add: 'Thêm người dùng',
    search: 'Tìm theo tên, email, số điện thoại',
    searchLabel: 'Tìm kiếm',
    allRoles: 'Tất cả vai trò',
    allStatuses: 'Tất cả trạng thái',
    active: 'Đang hoạt động',
    locked: 'Đã khoá',
    you: 'Bạn',
    empty: 'Không có người dùng phù hợp',
    loadError: 'Không tải được danh sách người dùng.',
    total: 'Tổng số: {n}',
    prev: 'Trang trước',
    next: 'Trang sau',
    pageOf: 'Trang {page}/{total}',
  },
  columns: {
    fullName: 'Họ tên',
    email: 'Email',
    phone: 'Số điện thoại',
    role: 'Vai trò',
    status: 'Trạng thái',
    actions: 'Thao tác',
  },
  form: {
    createTitle: 'Thêm người dùng',
    editTitle: 'Sửa người dùng',
    password: 'Mật khẩu',
    newPassword: 'Mật khẩu mới',
    newPasswordHint: 'Để trống nếu không đổi mật khẩu.',
    selfHint:
      'Đây là tài khoản của bạn: không thể tự đổi vai trò hoặc đặt lại mật khẩu tại đây.',
    roleHint:
      'Đổi vai trò có hiệu lực ngay và người đó phải đăng nhập lại khi phiên hiện tại hết hạn.',
    requiredName: 'Họ tên tối thiểu 2 ký tự',
    requiredEmail: 'Email không hợp lệ',
    requiredPassword: 'Mật khẩu tối thiểu 8 ký tự',
    save: 'Lưu',
    saving: 'Đang lưu...',
    cancel: 'Huỷ',
  },
  actions: {
    edit: 'Sửa',
    lock: 'Khoá',
    unlock: 'Mở khoá',
    remove: 'Xoá',
    selfBlocked: 'Không thể tự khoá hoặc xoá tài khoản của mình',
  },
  confirm: {
    lockTitle: 'Khoá tài khoản {name}?',
    lockDesc:
      'Người này bị đăng xuất và không đăng nhập được cho đến khi được mở khoá.',
    deleteTitle: 'Xoá tài khoản {name}?',
    deleteDesc:
      'Nếu tài khoản chưa có dữ liệu, nó bị xoá vĩnh viễn và không khôi phục được. Nếu đã có đơn hàng, đánh giá hoặc tin nhắn, tài khoản chỉ bị vô hiệu hoá.',
    working: 'Đang xử lý...',
  },
  result: {
    created: 'Đã tạo người dùng.',
    updated: 'Đã cập nhật người dùng.',
    locked: 'Đã khoá tài khoản.',
    unlocked: 'Đã mở khoá tài khoản.',
    deleted: 'Đã xoá tài khoản.',
    deactivated:
      'Tài khoản có dữ liệu lịch sử nên không bị xoá, chỉ bị vô hiệu hoá (đơn hàng: {orders}, đánh giá: {reviews}, tin nhắn: {chatMessages}).',
    error: 'Thao tác không thành công.',
  },
} as const;
