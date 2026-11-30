-- Perfume Store: cấu trúc CSDL và dữ liệu demo (PostgreSQL 16 trở lên)
--
-- CHỈ chạy trên một database RỖNG:
--   psql -v ON_ERROR_STOP=1 -U <user> -d <database> -f database/perfume_store.sql
--
-- Tài khoản demo (chỉ dùng để chấm bài, không dùng cho môi trường thật):
--   admin@perfume.test                              Admin@123
--   nhanvien1@perfume.test, nhanvien2@perfume.test  Staff@123
--   (nhanvien2 được gán vai trò "Thu ngân")
--   khach1@perfume.test ... khach4@perfume.test     Customer@123
--
-- Bảng drizzle.__drizzle_migrations được kèm theo để `db:migrate` sau này
-- không tạo lại các bảng đã có.
-- File được sinh bởi scripts/export-sql.mjs, không sửa tay.

BEGIN;

-- Ứng dụng lưu thời gian theo giờ UTC (có hiệu lực từ kết nối mới)
DO $$
BEGIN
  EXECUTE format('ALTER DATABASE %I SET timezone TO %L', current_database(), 'UTC');
END
$$;

--
-- PostgreSQL database dump
--



SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA drizzle;


--
-- Name: chat_sender_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.chat_sender_role AS ENUM (
    'customer',
    'admin',
    'staff'
);


--
-- Name: conversation_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.conversation_status AS ENUM (
    'open',
    'closed'
);


--
-- Name: invoice_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.invoice_status AS ENUM (
    'issued',
    'void'
);


--
-- Name: order_payment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_payment_status AS ENUM (
    'unpaid',
    'pending',
    'processing',
    'paid',
    'failed',
    'cancelled',
    'refunded'
);


--
-- Name: order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_status AS ENUM (
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled'
);


--
-- Name: payment_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_status AS ENUM (
    'PENDING',
    'PROCESSING',
    'PAID',
    'FAILED',
    'CANCELLED',
    'REFUNDED'
);


--
-- Name: review_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.review_status AS ENUM (
    'pending',
    'approved',
    'rejected'
);


--
-- Name: role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.role AS ENUM (
    'admin',
    'staff',
    'customer'
);


--
-- Name: voucher_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.voucher_type AS ENUM (
    'percentage',
    'fixed'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: -
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE; Schema: drizzle; Owner: -
--

CREATE SEQUENCE drizzle.__drizzle_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: -
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- Name: brands; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brands (
    id character varying(36) NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    logo character varying(500),
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_items (
    id character varying(36) NOT NULL,
    cart_id character varying(36) NOT NULL,
    product_id character varying(36) NOT NULL,
    variant_id character varying(36) NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: carts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.carts (
    id character varying(36) NOT NULL,
    user_id character varying(36) NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id character varying(36) NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    image character varying(500),
    parent_id character varying(36),
    sort_order integer DEFAULT 0,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id character varying(36) NOT NULL,
    conversation_id character varying(36) NOT NULL,
    sender_id character varying(36) NOT NULL,
    sender_role public.chat_sender_role NOT NULL,
    content text,
    image_url character varying(500),
    product_id character varying(36),
    is_read boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id character varying(36) NOT NULL,
    customer_id character varying(36),
    guest_id character varying(36),
    assigned_staff_id character varying(36),
    status public.conversation_status DEFAULT 'open'::public.conversation_status,
    last_message_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: inventories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventories (
    variant_id character varying(36) NOT NULL,
    supplier_id character varying(36),
    quantity integer DEFAULT 0 NOT NULL,
    purchase_price numeric(12,2),
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT inventories_quantity_check CHECK ((quantity >= 0))
);


--
-- Name: inventory_receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventory_receipts (
    id character varying(36) NOT NULL,
    variant_id character varying(36) NOT NULL,
    supplier_id character varying(36) NOT NULL,
    quantity integer NOT NULL,
    purchase_price numeric(12,2) NOT NULL,
    note text,
    created_by character varying(36),
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT inventory_receipts_quantity_check CHECK ((quantity > 0))
);


--
-- Name: invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.invoices (
    id character varying(36) NOT NULL,
    invoice_number character varying(50) NOT NULL,
    order_id character varying(36) NOT NULL,
    order_number character varying(50) NOT NULL,
    customer_id character varying(36) NOT NULL,
    customer_name character varying(255),
    customer_phone character varying(50),
    customer_email character varying(255),
    customer_address text,
    items json NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    discount numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    shipping_fee numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    total numeric(12,2) NOT NULL,
    voucher_code character varying(50),
    payment_method character varying(50),
    payment_status character varying(20),
    status public.invoice_status DEFAULT 'issued'::public.invoice_status NOT NULL,
    issued_by character varying(36),
    issued_by_name character varying(255),
    issued_at timestamp without time zone DEFAULT now() NOT NULL,
    voided_at timestamp without time zone,
    void_reason text
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id character varying(36) NOT NULL,
    user_id character varying(36) NOT NULL,
    title character varying(255) NOT NULL,
    body text,
    is_read boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    id character varying(36) NOT NULL,
    order_id character varying(36) NOT NULL,
    product_id character varying(36) NOT NULL,
    variant_id character varying(36),
    variant_name character varying(255),
    sku character varying(100),
    product_name character varying(255) NOT NULL,
    product_image character varying(500),
    quantity numeric(10,0) NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    total_price numeric(12,2) NOT NULL
);


--
-- Name: order_status_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_status_history (
    id character varying(36) NOT NULL,
    order_id character varying(36) NOT NULL,
    status public.order_status NOT NULL,
    note text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id character varying(36) NOT NULL,
    order_number character varying(50) NOT NULL,
    user_id character varying(36) NOT NULL,
    status public.order_status DEFAULT 'pending'::public.order_status NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    discount numeric(12,2) DEFAULT '0'::numeric,
    shipping_fee numeric(12,2) DEFAULT '0'::numeric,
    total numeric(12,2) NOT NULL,
    shipping_address json,
    note text,
    voucher_code character varying(50),
    payment_method character varying(50) DEFAULT 'cod'::character varying,
    payment_status public.order_payment_status DEFAULT 'unpaid'::public.order_payment_status NOT NULL,
    cancel_reason text,
    stock_deducted boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: payment_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payment_history (
    id character varying(36) NOT NULL,
    payment_id character varying(36) NOT NULL,
    status public.payment_status NOT NULL,
    message text,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.payments (
    id character varying(36) NOT NULL,
    order_id character varying(36) NOT NULL,
    payment_method character varying(32) NOT NULL,
    payment_status public.payment_status DEFAULT 'PENDING'::public.payment_status NOT NULL,
    amount numeric(12,2) NOT NULL,
    transaction_id character varying(100),
    gateway_transaction_id character varying(255),
    gateway_response json,
    idempotency_key character varying(64),
    paid_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: product_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_images (
    id character varying(36) NOT NULL,
    product_id character varying(36) NOT NULL,
    variant_id character varying(36),
    image_url character varying(500) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: product_option_values; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_option_values (
    id character varying(36) NOT NULL,
    option_id character varying(36) NOT NULL,
    value character varying(100) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: product_options; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_options (
    id character varying(36) NOT NULL,
    product_id character varying(36) NOT NULL,
    name character varying(100) NOT NULL,
    sort_order integer DEFAULT 0 NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: product_variants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_variants (
    id character varying(36) NOT NULL,
    product_id character varying(36) NOT NULL,
    sku character varying(100) NOT NULL,
    price numeric(12,2) NOT NULL,
    compare_price numeric(12,2),
    weight numeric(10,2),
    is_active boolean DEFAULT true NOT NULL,
    image_url character varying(500),
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    price_mode character varying(10) DEFAULT 'manual'::character varying NOT NULL,
    markup_percent numeric(7,2)
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id character varying(36) NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    price numeric(12,2) NOT NULL,
    compare_price numeric(12,2),
    sku character varying(100),
    images json DEFAULT '[]'::json,
    thumbnail_url character varying(500),
    category_id character varying(36),
    brand_id character varying(36),
    is_featured boolean DEFAULT false,
    is_active boolean DEFAULT true NOT NULL,
    status character varying(20) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.refresh_tokens (
    id character varying(36) NOT NULL,
    user_id character varying(36) NOT NULL,
    token_hash character varying(64) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    revoked_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviews (
    id character varying(36) NOT NULL,
    product_id character varying(36) NOT NULL,
    user_id character varying(36) NOT NULL,
    rating integer NOT NULL,
    comment text,
    status public.review_status DEFAULT 'approved'::public.review_status NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settings (
    id character varying(36) NOT NULL,
    key character varying(100) NOT NULL,
    value text,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: staff_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.staff_roles (
    id character varying(36) NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    permissions json DEFAULT '[]'::json NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    id character varying(36) NOT NULL,
    name character varying(255) NOT NULL,
    contact_name character varying(150),
    phone character varying(30),
    email character varying(255),
    address text,
    note text,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: user_addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_addresses (
    id character varying(36) NOT NULL,
    user_id character varying(36) NOT NULL,
    label character varying(50),
    full_name character varying(255) NOT NULL,
    phone character varying(20) NOT NULL,
    province character varying(100) NOT NULL,
    district character varying(100) NOT NULL,
    ward character varying(100) NOT NULL,
    street character varying(255) NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id character varying(36) NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    full_name character varying(255) NOT NULL,
    phone character varying(20),
    avatar character varying(500),
    role public.role DEFAULT 'customer'::public.role NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    staff_role_id character varying(36)
);


--
-- Name: variant_option_values; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.variant_option_values (
    id character varying(36) NOT NULL,
    variant_id character varying(36) NOT NULL,
    option_value_id character varying(36) NOT NULL
);


--
-- Name: vouchers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vouchers (
    id character varying(36) NOT NULL,
    code character varying(50) NOT NULL,
    description character varying(500),
    type public.voucher_type NOT NULL,
    value numeric(12,2) NOT NULL,
    min_order_amount numeric(12,2),
    max_discount numeric(12,2),
    usage_limit integer,
    used_count integer DEFAULT 0,
    starts_at timestamp without time zone,
    expires_at timestamp without time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- Data for Name: __drizzle_migrations; Type: TABLE DATA; Schema: drizzle; Owner: -
--

INSERT INTO drizzle.__drizzle_migrations (id, hash, created_at) VALUES (1, '5392e90f6801e87850344e3b667aad18cda3290aa71981b62085bc26580f0510', 1795997438708);
INSERT INTO drizzle.__drizzle_migrations (id, hash, created_at) VALUES (2, 'e545c9211d515f20022460aca8354dfd493e978ac722d0d3b0f87540e3917a53', 1796051427305);
INSERT INTO drizzle.__drizzle_migrations (id, hash, created_at) VALUES (3, '3421c21917c21633f1b4c435bc48dca61cdee49f2679732faa82cff34cc11e14', 1796051930994);
INSERT INTO drizzle.__drizzle_migrations (id, hash, created_at) VALUES (4, '579462783a2f875104f012443485ab6ec5a487409c929f82aeb4db2926ce492f', 1796051933387);


--
-- Data for Name: brands; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('dd22d720-c0cd-4505-8f4d-2f3abcbde784', 'Khadlaj', 'khadlaj', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('1ad5e6ef-8208-4c2f-8d42-199fd8c3ba81', 'Fragrance World', 'fragrance-world', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('88f0e5f9-dddb-4e5c-ad57-b2583936c0b0', 'YSL', 'ysl', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('fbcf50ee-e91c-40bb-99e3-b0ca743ab2f1', 'Armaf', 'armaf', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('9349a1c1-f6ea-49f3-98f3-679ff1918895', 'Ralph Lauren', 'ralph-lauren', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('b1cdd2f9-7898-4403-83eb-1770d27f6ec5', 'Versace', 'versace', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('ccd745d3-f38a-46e3-9977-ae6b073238d4', 'Mont Blanc', 'mont-blanc', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('47d0fdc1-894b-43b5-9f45-3e8757b5841a', 'Dior', 'dior', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('e9f09dcf-b845-45e2-885b-3910fc1d6c8a', 'Chanel', 'chanel', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('43c3c5be-552d-4f71-baca-d94fd25f6e0e', 'Giorgio Armani', 'giorgio-armani', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('6a60a1e3-eabd-41ca-9e38-b321c0c19a1b', 'Tom Ford', 'tom-ford', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('e11d2b0b-6601-40d1-b367-989f45855ca9', 'Prada', 'prada', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('09de6d53-8fd5-43b6-8b18-d46cefea202a', 'Burberry', 'burberry', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('04f193c5-bf5f-4d6e-a158-b54efebd60ad', 'Hugo Boss', 'hugo-boss', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('676d1e6d-d609-4568-b7bc-1e005a7af471', 'Jean Paul Gaultier', 'jean-paul-gaultier', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('0beb26c0-aca9-4574-8c9a-9dfe923b05ad', 'Creed', 'creed', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('55047b5d-84f7-437f-984c-fb8c7e2c7b59', 'Lattafa', 'lattafa', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('3e4b98b8-3d3e-43ba-a838-ce0d1babe988', 'Narciso Rodriguez', 'narciso-rodriguez', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('56cd7b8d-db8a-47a1-b748-817e02aa17cf', 'Calvin Klein', 'calvin-klein', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('f0cfadcc-7547-44fe-a8dc-dffb54fe6b47', 'Moschino', 'moschino', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('041be055-89a7-4ffa-880d-e02790075750', 'Dolce & Gabbana', 'dolce-gabbana', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('941d28db-18a8-41dd-ba88-90c99f4e5214', 'Mugler', 'mugler', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('0fbc2cbb-b140-4741-b09d-bc8f62dec1bc', 'Chloé', 'chloe', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('157f841f-9e61-49ae-b9fe-56c9b64656ad', 'Paco Rabanne', 'paco-rabanne', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('adb32944-6f6f-43fa-99cd-e9e2e66325fc', 'Lancôme', 'lancome', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('619014ec-008a-4da9-a994-685e7db1bed0', 'Gucci', 'gucci', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('f3730ef5-d85f-493d-8f9c-f8e4377a8eb4', 'Viktor & Rolf', 'viktor-rolf', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('3af4f56a-8272-490d-ae2d-3777d17e7164', 'Carolina Herrera', 'carolina-herrera', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('7d8b0dc4-cac2-4b50-90aa-75fe24467353', 'Marc Jacobs', 'marc-jacobs', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('d089c678-57ea-4056-9f2c-fc7db4072aa3', 'Maison Asrar', 'maison-asrar', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('e0b84466-014b-47ae-9a70-e33b5f7f15c6', 'Black Paw', 'black-paw', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('8aa83ef7-2721-4ce1-bc78-e3d0f76dfb93', 'Alex', 'alex', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('2c64e9a6-6225-4a41-bb09-8ef29797faf0', 'Clean', 'clean', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('01e5f51c-a058-40f5-a065-4d3d6733eda2', 'Maison Margiela', 'maison-margiela', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('d40416b6-165d-41fe-afd2-0d331ad75f7b', 'Mancera', 'mancera', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('2cab8744-baae-496a-a0dd-cf5ceec67d43', 'Maison Francis Kurkdjian', 'maison-francis-kurkdjian', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('de4607f6-860b-4c2e-a48e-132e1ad83651', 'Le Labo', 'le-labo', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('8ce21af9-86c5-40cd-a8ae-f980e96b3b2d', 'Jo Malone', 'jo-malone', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('2148c28e-adba-433e-8729-46c66981ab26', 'Byredo', 'byredo', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('b0635099-6ae7-40a2-97b1-938a46740fb9', 'Initio', 'initio', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('665423d4-b695-485f-99d6-965ea00e10d4', 'Kilian', 'kilian', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('9b92db69-f939-41fc-935d-dba17e16629a', 'Amouage', 'amouage', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('be8d8f86-e88f-4313-b911-d9fdc18c1d7d', 'Xerjoff', 'xerjoff', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.brands (id, name, slug, description, logo, is_active, created_at, updated_at) VALUES ('641949e2-7875-4609-9062-d36215a01d88', 'Parfums de Marly', 'parfums-de-marly', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');


--
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.cart_items (id, cart_id, product_id, variant_id, quantity, created_at) VALUES ('9844a542-675c-44f5-af9a-f279800a7f6e', '49376545-216e-44d8-b86b-ba21a199ba8d', '4aec5f21-e3fb-4152-958e-782545d2a8f6', '16fc8f1a-7ccf-48a1-8357-3819c44549a4', 2, '2026-11-29 14:00:00');
INSERT INTO public.cart_items (id, cart_id, product_id, variant_id, quantity, created_at) VALUES ('0ec51fc5-16c3-4140-8ba3-fde7186a90c2', '49376545-216e-44d8-b86b-ba21a199ba8d', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', '1a4203eb-5aeb-4381-977d-b540ca019c02', 1, '2026-11-29 14:00:00');
INSERT INTO public.cart_items (id, cart_id, product_id, variant_id, quantity, created_at) VALUES ('1eb2bcfe-833b-4edd-8b86-cc045483f58f', '5be1efe1-64a5-435c-979b-91ebd89e3d36', 'a851abaa-c890-45d8-b090-98bb493b9b7c', '197d6f0a-1951-428d-b0c0-ad329fb11b11', 1, '2026-11-29 14:00:00');


--
-- Data for Name: carts; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.carts (id, user_id, created_at, updated_at) VALUES ('49376545-216e-44d8-b86b-ba21a199ba8d', '7843e9d6-af83-41ec-95e7-34bfa80452e6', '2026-11-29 14:00:00', '2026-11-29 14:00:00');
INSERT INTO public.carts (id, user_id, created_at, updated_at) VALUES ('5be1efe1-64a5-435c-979b-91ebd89e3d36', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', '2026-11-29 14:00:00', '2026-11-29 14:00:00');


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categories (id, name, slug, description, image, parent_id, sort_order, is_active, created_at, updated_at) VALUES ('1e76682a-1137-4d03-82bd-0ec834da6daa', 'Nam', 'nam', 'Nước hoa dành cho Nam', NULL, NULL, 1, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.categories (id, name, slug, description, image, parent_id, sort_order, is_active, created_at, updated_at) VALUES ('4cbebae4-d387-4af8-9395-33410d27bce8', 'Nữ', 'nu', 'Nước hoa dành cho Nữ', NULL, NULL, 2, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.categories (id, name, slug, description, image, parent_id, sort_order, is_active, created_at, updated_at) VALUES ('ef5e4285-eafa-4462-b630-996e45770b2d', 'Unisex', 'unisex', 'Nước hoa Unisex', NULL, NULL, 3, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');


--
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.chat_messages (id, conversation_id, sender_id, sender_role, content, image_url, product_id, is_read, created_at) VALUES ('1e5fa27b-43d7-4a2c-95b0-63213908253b', '02b109e2-4325-4598-88ae-c2b703899254', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'customer', 'Shop ơi, chai này bản full còn hàng không?', NULL, 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', true, '2026-11-27 07:00:00');
INSERT INTO public.chat_messages (id, conversation_id, sender_id, sender_role, content, image_url, product_id, is_read, created_at) VALUES ('9d5ec65c-601e-477a-a5a8-48dd969a323c', '02b109e2-4325-4598-88ae-c2b703899254', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'admin', 'Dạ còn ạ, bản full 75ml đang sẵn hàng.', NULL, NULL, true, '2026-11-27 07:05:00');
INSERT INTO public.chat_messages (id, conversation_id, sender_id, sender_role, content, image_url, product_id, is_read, created_at) VALUES ('5049cf80-cb41-4a64-81cd-5b75a38b924e', '02b109e2-4325-4598-88ae-c2b703899254', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'customer', 'Cảm ơn shop, mình đặt nhé.', NULL, NULL, false, '2026-11-27 07:12:00');
INSERT INTO public.chat_messages (id, conversation_id, sender_id, sender_role, content, image_url, product_id, is_read, created_at) VALUES ('e09de2da-2456-41bb-a298-a59d0c4fe594', '46547c58-ce71-4590-a0e8-f6fe2ae8f477', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'customer', 'Đơn của mình bị huỷ thì bao giờ được hoàn tiền?', NULL, NULL, true, '2026-10-07 02:00:00');
INSERT INTO public.chat_messages (id, conversation_id, sender_id, sender_role, content, image_url, product_id, is_read, created_at) VALUES ('5a54b349-e688-4f8a-afcd-341f4088ac96', '46547c58-ce71-4590-a0e8-f6fe2ae8f477', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'admin', 'Dạ shop đã chuyển khoản hoàn tiền trong hôm nay ạ.', NULL, NULL, true, '2026-10-07 02:20:00');
INSERT INTO public.chat_messages (id, conversation_id, sender_id, sender_role, content, image_url, product_id, is_read, created_at) VALUES ('19bf3106-47fa-407e-bbac-083e41b5f554', 'b67bd056-bd92-45b4-8c53-fa0dd47f3bb4', 'f310a0d9-c677-43e9-8928-e5b5b55932a4', 'customer', 'Shop có bản chiết 5ml để thử trước không?', NULL, NULL, false, '2026-11-29 09:30:00');


--
-- Data for Name: conversations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.conversations (id, customer_id, guest_id, assigned_staff_id, status, last_message_at, created_at) VALUES ('02b109e2-4325-4598-88ae-c2b703899254', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', NULL, 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'open', '2026-11-27 07:12:00', '2026-11-27 07:00:00');
INSERT INTO public.conversations (id, customer_id, guest_id, assigned_staff_id, status, last_message_at, created_at) VALUES ('46547c58-ce71-4590-a0e8-f6fe2ae8f477', 'a6737b94-7d08-4641-881a-0da358aeaf19', NULL, '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'closed', '2026-10-07 02:20:00', '2026-10-07 02:00:00');
INSERT INTO public.conversations (id, customer_id, guest_id, assigned_staff_id, status, last_message_at, created_at) VALUES ('b67bd056-bd92-45b4-8c53-fa0dd47f3bb4', NULL, 'f310a0d9-c677-43e9-8928-e5b5b55932a4', NULL, 'open', '2026-11-29 09:30:00', '2026-11-29 09:30:00');


--
-- Data for Name: inventories; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('f1285350-67c4-45e9-884d-dc18c27e7504', '3812ec09-9faa-410d-990b-d86242acd738', 57, 63000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('49aaa45d-1477-4686-8635-e9a19a7d4fe6', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 440000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('070bfb26-3db6-458f-8c98-7c5d3fb220a4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 60, 59000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('bd2680e7-1c82-44a4-a05f-c21dd806d144', '3812ec09-9faa-410d-990b-d86242acd738', 15, 350000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('c0d3c5fe-2007-49af-8573-d88c9a86d842', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 38, 133000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('420c3b4d-65b1-4309-88f3-09e597a97cc2', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 7, 2360000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ae400ed7-63da-433c-afba-ac9f84a756b6', '3812ec09-9faa-410d-990b-d86242acd738', 60, 67000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('642e36a9-792d-46d4-8b37-4027d1186d95', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 14, 420000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('4052ede9-95d2-41ce-abc8-035f253b558c', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 60, 63000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('bac3302a-f4a2-4ca3-bb16-d822dadeee03', '3812ec09-9faa-410d-990b-d86242acd738', 15, 464000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ba688922-1055-4eee-bec0-63c0db91b0eb', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 112000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('e864ec66-bc7d-4ba5-a20b-67461cd4b5e9', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1610000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('3d8c855a-75b5-495e-b3fc-990169a40928', '3812ec09-9faa-410d-990b-d86242acd738', 40, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('718d42f3-2d7d-412d-a3c3-80dca0fd26b7', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 7, 1720000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('a0158f25-74dc-4dd2-b03e-2cfda9e7d527', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 40, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('e8a84fed-58c8-4bac-9b7d-53f16ba302df', '3812ec09-9faa-410d-990b-d86242acd738', 7, 1575000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('48161625-7520-414e-88f5-76904fd43bf1', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 43, 126000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('e7502d99-03fb-4a74-bc71-5318bd55badf', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2560000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('1a9edbee-a89c-4463-a93d-32512968073a', '3812ec09-9faa-410d-990b-d86242acd738', 40, 140000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('73798df9-fc8d-4b86-a082-2c3c56588d07', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 5, 2380000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('750a1a95-08fe-41bf-934d-514efeafbf8b', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 40, 119000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('52cd5c61-76da-4f44-af94-ca763340c98b', '3812ec09-9faa-410d-990b-d86242acd738', 8, 2120000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('7b3b50de-32c9-4456-b206-39328acecf56', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 147000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('4a45bdee-9e27-495f-a58e-56db4aa15c79', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2310000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('a07f9932-7305-485d-8d43-82b1b198275b', '3812ec09-9faa-410d-990b-d86242acd738', 25, 196000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('136496f9-2e83-4aeb-8f8b-327d4426d7fa', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 4, 3840000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('2606219b-9976-48b9-b49e-29b92c667f24', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 119000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ea7ca8bc-4283-4aac-8bac-ab4aaf06f279', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1750000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ce5a2335-54ef-4536-9177-888325e6f9b7', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('45022b18-9eff-4ce9-80dc-62f79a83559b', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1760000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('b3d26471-6192-4cbb-b4e8-078b40813a6e', '3812ec09-9faa-410d-990b-d86242acd738', 35, 112000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('4a6a4366-182a-4de4-acf1-3dee5891a3ee', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1505000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('3a105e14-cf3f-4500-9e90-f2ed987ec8c1', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('60122ec7-cc81-48d5-a901-69955b074b53', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1720000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('6edb212e-3124-44b9-9a54-13a07ef2db9a', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 98000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('2d52c7f0-bec6-4b48-b939-2e75055cff47', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 10, 1365000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('2e7ed84d-5c64-4dc5-a335-015b5c6ff1ec', '3812ec09-9faa-410d-990b-d86242acd738', 35, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('7b61de4c-7b69-42c2-9124-f9ddeb42bc94', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1840000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('c05f6cce-30db-4a85-a49e-aff70fae8e11', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 20, 245000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('64c68c15-0915-4b2b-ad9d-f5909c8be3d2', '3812ec09-9faa-410d-990b-d86242acd738', 3, 4760000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('62ed5c04-2295-4f8e-a304-e1492b032a2c', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 60, 56000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('6ebcfb96-4f86-40a9-b763-59d92672cd6c', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 13, 416000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('13ba3275-1b6f-4f70-9cf0-dcca6292a2f5', '3812ec09-9faa-410d-990b-d86242acd738', 35, 133000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('e1c18f00-94cd-48d3-9628-6ebef61f0f3b', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 7, 1925000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('89da76ab-2448-4f38-a7cc-1111c11b291b', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 40, 98000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('f23c01d2-8850-4a9c-b310-cf1f574ecf82', '3812ec09-9faa-410d-990b-d86242acd738', 10, 1480000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('3155317f-c323-4c7c-98ec-2bab7d763dc8', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('caff7445-d661-4d25-9524-6dce0ef04262', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1505000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('8435b4a3-2ee8-487f-b926-f9767054a1e9', '3812ec09-9faa-410d-990b-d86242acd738', 60, 59000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('4748e6b3-9a3f-4e29-8c55-7763bea0fa44', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 416000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('b1f4b22f-1d2f-4310-856d-d23ce90b5c3a', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('a994168b-c4e0-4ed6-a7d4-722cb97026d0', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1365000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('29720e18-8466-488a-9f7d-fea4268af6a5', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 126000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('726f9b14-6436-4e86-98ba-0c3f6f0449ba', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 2280000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('0c7081f9-1815-4b76-8e5b-729534f634d3', '3812ec09-9faa-410d-990b-d86242acd738', 35, 126000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('1a4203eb-5aeb-4381-977d-b540ca019c02', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1890000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('4b531288-bbdd-4d56-be98-616cac264c40', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('0f6ff087-402b-46a9-9d8a-1a5fe238a288', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1640000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('59721f18-175f-49d7-b514-49b41a7b3074', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 147000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 5, 2170000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('63844ce2-cf26-4052-84ed-815b3ec45bd6', '3812ec09-9faa-410d-990b-d86242acd738', 35, 119000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('f83a15c2-a3ba-4de6-83ef-6c90e5ba0304', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 2200000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('94be689d-ef5d-4496-a01f-725495939233', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 33, 133000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('6f30aa4c-2428-47cd-aa97-95ef24eda252', '3812ec09-9faa-410d-990b-d86242acd738', 7, 2030000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('0432f31a-95c8-41f6-8dc2-1c13c8448a17', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 112000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('5bba52fc-a108-4a46-b608-8a32592f4a33', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 7, 1880000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('a7d1e750-d328-4e76-8ff4-5101586658c1', '3812ec09-9faa-410d-990b-d86242acd738', 33, 126000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('aa65575d-cdde-4bad-99c6-7f948396f9d4', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1855000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('5bfcbc85-54db-4941-94a1-a9d39fa22046', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 30, 140000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('02b7f857-95be-4724-8d7e-5fde22c79e11', '3812ec09-9faa-410d-990b-d86242acd738', 6, 2440000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('167a39f3-6d8e-496b-8a40-95939f5f647d', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 30, 133000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('1c7db1ca-1174-4e45-be6b-4f0265f5651e', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2065000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('6ffaa546-4ae7-4b14-ad28-833b6c75e9ab', '3812ec09-9faa-410d-990b-d86242acd738', 35, 105000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('3fa9c4c5-02ee-426b-8807-e36c06bd96c5', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1640000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('e98bc244-a93f-4318-9f61-cad8b93f88f2', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 112000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('84a60c25-b0b6-40e6-accf-63c9047dee8f', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1575000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('1ea753c0-a3b1-4ab0-8c1a-bc0e87261bd9', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 98000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('538a7dce-df24-4852-98c3-bad7f2ba8d0a', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 9, 1560000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('c7e76010-9736-4e22-a657-54028521affd', '3812ec09-9faa-410d-990b-d86242acd738', 30, 133000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('7813f99a-d4bb-46d4-809e-bdee041d5066', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 6, 2030000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('28dd552d-56f4-4635-8005-500c497ffe94', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 45, 84000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('46a80e2a-3e2f-4bdc-a95c-0ed2c47cb0b5', '3812ec09-9faa-410d-990b-d86242acd738', 12, 600000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('df014722-3d8b-4535-90d6-f8606c492660', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 45, 84000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('98304261-658f-4be0-b31e-dec0f542a182', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 12, 525000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('a1cbdd2c-8543-4e1c-9f21-d2bd42ced89e', '3812ec09-9faa-410d-990b-d86242acd738', 45, 77000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('d483570a-7b09-41cd-8db5-d87c87b0498f', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 0, 520000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('1d41457a-a808-4c09-9d23-91372205f132', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 50, 59000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('c0806f71-9e18-4b07-9c7b-203a7af13b8b', '3812ec09-9faa-410d-990b-d86242acd738', 15, 364000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('c5ad42c0-d646-4b4d-b3d3-d28eeda673b6', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 50, 63000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('53ba95f2-412f-464c-9a4c-aa5cd10b02bc', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 448000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('d2759ee7-26df-4c2f-920a-653ecec787e7', '3812ec09-9faa-410d-990b-d86242acd738', 50, 59000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('87b58475-dd42-42ac-bc83-2f29cdb75eba', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 371000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('61ab22d5-f4f1-49df-be46-c93ae3fcc610', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 50, 63000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('0b332934-2094-49ec-99b4-e15c1522b08d', '3812ec09-9faa-410d-990b-d86242acd738', 15, 440000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('6eb054e4-da49-41c6-97be-3c81634b8e0e', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 30, 154000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('88f591cd-31bd-4094-ac91-88961efea613', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2240000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('826c56eb-c404-4454-bc4d-2045049ce352', '3812ec09-9faa-410d-990b-d86242acd738', 30, 161000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ee0dd5f8-e63e-4f70-a1a9-d9c03182ecd2', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 6, 2640000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('16fc8f1a-7ccf-48a1-8357-3819c44549a4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 25, 182000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('98c1190b-fecf-40c4-b791-a43035f7fbac', '3812ec09-9faa-410d-990b-d86242acd738', 5, 2940000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('5b865f11-e753-4255-9ecc-07e2c75d34e0', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 13, 294000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ac17dfa5-3999-4d7d-bf5d-ee186d1ba345', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 3, 6240000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('70c4fec0-a59d-4a46-b5a8-9a9299b2f15a', '3812ec09-9faa-410d-990b-d86242acd738', 20, 245000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('a30f2f48-62be-4476-a635-b814d145ca9b', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 3, 3640000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('c202e494-b34f-4113-9520-c3276beac3b4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 20, 224000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('65642367-30d4-468d-9968-08b9e078f003', '3812ec09-9faa-410d-990b-d86242acd738', 4, 4640000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('9f0edae9-9dab-4400-babd-a02009c0ecc6', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 25, 161000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ba8fe3c2-c0c1-4510-9e01-f025a6473614', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 5, 2380000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('b714f5be-eeee-4574-8522-789a781aef48', '3812ec09-9faa-410d-990b-d86242acd738', 20, 203000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('4c9f6c90-3b20-4923-bd97-b5f186f277b5', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 4, 3920000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('197d6f0a-1951-428d-b0c0-ad329fb11b11', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 238000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('090fda3b-81d0-46db-bb76-0a1d849e7ca5', '3812ec09-9faa-410d-990b-d86242acd738', 3, 4340000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('5f41bb46-c8b4-47be-b8f2-2a32fd3da750', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 231000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('840e24e8-9175-45ce-ae77-c1e740d076d4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 3, 5520000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('b0232984-11bc-4382-a327-b06038efd048', '3812ec09-9faa-410d-990b-d86242acd738', 15, 245000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('def96785-312a-421c-8043-c260fd8cdb54', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 3, 5040000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('9ee3b023-2849-4679-b121-cc904d13f6b5', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 252000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('72588af2-465c-41fa-a002-50cfbfd38f89', '3812ec09-9faa-410d-990b-d86242acd738', 3, 6000000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('8959b4dc-0c94-454c-8a51-3b669a8a7af1', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 20, 210000.00, '2026-05-20 02:00:00');
INSERT INTO public.inventories (variant_id, supplier_id, quantity, purchase_price, updated_at) VALUES ('ac6619af-49ed-4766-a02e-b687f0cef739', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 4, 3920000.00, '2026-05-20 02:00:00');


--
-- Data for Name: inventory_receipts; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('df8811b0-ee60-408f-82dc-a7b2ac19ecaa', 'f1285350-67c4-45e9-884d-dc18c27e7504', '3812ec09-9faa-410d-990b-d86242acd738', 60, 63000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('6e815111-6886-4833-ba9e-f3f98bb5fffd', '49aaa45d-1477-4686-8635-e9a19a7d4fe6', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 440000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('a75f390f-b093-4d3c-9ad4-7bec87d73c55', '070bfb26-3db6-458f-8c98-7c5d3fb220a4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 60, 59000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('5048b6f7-cd89-47e0-b0b3-769e971de972', 'bd2680e7-1c82-44a4-a05f-c21dd806d144', '3812ec09-9faa-410d-990b-d86242acd738', 15, 350000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('bf82536e-5700-4c0e-89c5-51eb7ae53b37', 'c0d3c5fe-2007-49af-8573-d88c9a86d842', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 133000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('51e8d5f9-81d1-4994-bc8c-e7046d8dc694', '420c3b4d-65b1-4309-88f3-09e597a97cc2', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 2360000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('b5ca1510-4ba2-4946-93a2-c3be94904008', 'ae400ed7-63da-433c-afba-ac9f84a756b6', '3812ec09-9faa-410d-990b-d86242acd738', 60, 67000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('efe7fea6-6d78-49c1-b202-992bd46937cd', '642e36a9-792d-46d4-8b37-4027d1186d95', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 420000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('69924d65-e4b4-464c-a3e0-557bd292fac1', '4052ede9-95d2-41ce-abc8-035f253b558c', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 60, 63000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('9ed4e30a-f416-43ba-9e4b-f450a596ec4c', 'bac3302a-f4a2-4ca3-bb16-d822dadeee03', '3812ec09-9faa-410d-990b-d86242acd738', 15, 464000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('728fd92b-bc95-4e90-87e4-6a9c9b959246', 'ba688922-1055-4eee-bec0-63c0db91b0eb', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 112000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('d1d0a6e7-e36c-4f11-a67e-cd49258d6acd', 'e864ec66-bc7d-4ba5-a20b-67461cd4b5e9', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1610000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('e9d68e2f-a64e-4cde-a860-7081b34084d1', '3d8c855a-75b5-495e-b3fc-990169a40928', '3812ec09-9faa-410d-990b-d86242acd738', 40, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('40da2f09-884a-4ac7-b818-53dd09253d3d', '718d42f3-2d7d-412d-a3c3-80dca0fd26b7', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1720000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('ac1a1fe0-9f96-4113-b1bf-ee079999357e', 'a0158f25-74dc-4dd2-b03e-2cfda9e7d527', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 40, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('3191c2d2-76a2-485a-809f-ee4c812f70f1', 'e8a84fed-58c8-4bac-9b7d-53f16ba302df', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1575000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('58a3c55d-7a1f-40ae-a894-e6cf37c91252', '48161625-7520-414e-88f5-76904fd43bf1', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 50, 126000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('291645f0-33e2-4f23-b9dd-a872e26fd0ab', 'e7502d99-03fb-4a74-bc71-5318bd55badf', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 2560000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('f4df1cc0-5238-47dc-bbae-82926f7ea369', '1a9edbee-a89c-4463-a93d-32512968073a', '3812ec09-9faa-410d-990b-d86242acd738', 40, 140000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('233ea9b1-8586-4195-aa3e-2c7c5fd50476', '73798df9-fc8d-4b86-a082-2c3c56588d07', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 6, 2380000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('ce3e4416-811e-4380-86fe-ff8ec0edc10e', '750a1a95-08fe-41bf-934d-514efeafbf8b', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 40, 119000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('919b4e25-28d2-4480-8c82-f00433a440b5', '52cd5c61-76da-4f44-af94-ca763340c98b', '3812ec09-9faa-410d-990b-d86242acd738', 8, 2120000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('85aaf7af-5854-4617-8c47-7df314eaf73a', '7b3b50de-32c9-4456-b206-39328acecf56', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 147000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('5c3bda61-bf09-4e19-b61b-7d060d40826a', '4a45bdee-9e27-495f-a58e-56db4aa15c79', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2310000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('4e9212ef-d614-4347-8361-ef4e9d57851d', 'a07f9932-7305-485d-8d43-82b1b198275b', '3812ec09-9faa-410d-990b-d86242acd738', 25, 196000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('aff071a3-d194-43be-821f-a21a5efc05a5', '136496f9-2e83-4aeb-8f8b-327d4426d7fa', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 4, 3840000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('01a936ae-e146-4878-966c-10589a7247b8', '2606219b-9976-48b9-b49e-29b92c667f24', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 119000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('5784cf38-1b30-4359-bffd-a93613e9436f', 'ea7ca8bc-4283-4aac-8bac-ab4aaf06f279', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1750000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('9626be6f-4d76-4099-9375-5c34b9dce337', 'ce5a2335-54ef-4536-9177-888325e6f9b7', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('f54d0795-10ba-416f-8937-95c6ca257224', '45022b18-9eff-4ce9-80dc-62f79a83559b', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1760000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('10d459f3-08b5-470b-8fef-7b6b999929b6', 'b3d26471-6192-4cbb-b4e8-078b40813a6e', '3812ec09-9faa-410d-990b-d86242acd738', 35, 112000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('2e26098a-316e-42ba-b9c6-b0b8387be193', '4a6a4366-182a-4de4-acf1-3dee5891a3ee', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1505000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('f31aa372-e121-4564-9dee-14e56d11597e', '3a105e14-cf3f-4500-9e90-f2ed987ec8c1', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('9959fc91-eb70-4416-abc2-d6be236f12ca', '60122ec7-cc81-48d5-a901-69955b074b53', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1720000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('984918e3-575d-496d-8993-fc5c5bace0c4', '6edb212e-3124-44b9-9a54-13a07ef2db9a', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 98000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('240d7b28-5b76-4975-90f1-20dbaca3fb70', '2d52c7f0-bec6-4b48-b939-2e75055cff47', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 10, 1365000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('f7e0b77a-17aa-4d95-bfef-ecb0317e8fa0', '2e7ed84d-5c64-4dc5-a335-015b5c6ff1ec', '3812ec09-9faa-410d-990b-d86242acd738', 35, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('b347cc26-1ad6-4091-980f-a4f342994c5c', '7b61de4c-7b69-42c2-9124-f9ddeb42bc94', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1840000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('51493b28-a5f2-4e3b-8a6f-f7b3bf796ea4', 'c05f6cce-30db-4a85-a49e-aff70fae8e11', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 20, 245000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('257f5be3-fbe6-48df-afe3-6761e4422858', '64c68c15-0915-4b2b-ad9d-f5909c8be3d2', '3812ec09-9faa-410d-990b-d86242acd738', 3, 4760000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('318c16f2-a485-4a86-ab76-fcf2a73e225c', '62ed5c04-2295-4f8e-a304-e1492b032a2c', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 60, 56000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('8504e1ca-061f-4561-a260-e496964280a7', '6ebcfb96-4f86-40a9-b763-59d92672cd6c', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 416000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('16a54709-26d8-4450-b7ff-329cd2b032b1', '13ba3275-1b6f-4f70-9cf0-dcca6292a2f5', '3812ec09-9faa-410d-990b-d86242acd738', 35, 133000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('0eefbb16-4fcf-4c22-97d8-8fc3f4bc60db', 'e1c18f00-94cd-48d3-9628-6ebef61f0f3b', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1925000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('49f4f807-88cc-444b-ab63-2caedc5b73c3', '89da76ab-2448-4f38-a7cc-1111c11b291b', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 40, 98000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('763b9def-3e58-4db0-bdde-b2e94be8b3c2', 'f23c01d2-8850-4a9c-b310-cf1f574ecf82', '3812ec09-9faa-410d-990b-d86242acd738', 10, 1480000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('c3a7549e-b1de-4e6d-bdbb-169f88045be2', '3155317f-c323-4c7c-98ec-2bab7d763dc8', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('03e5f4d5-ae96-496d-95d4-c346c33b395c', 'caff7445-d661-4d25-9524-6dce0ef04262', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1505000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('7a804ffb-07a7-4b3b-ad7c-9ed4ad4a7545', '8435b4a3-2ee8-487f-b926-f9767054a1e9', '3812ec09-9faa-410d-990b-d86242acd738', 60, 59000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('fc090328-25ce-4b0c-88ea-0f1004c80779', '4748e6b3-9a3f-4e29-8c55-7763bea0fa44', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 416000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('5c4eb013-a3ab-4b51-9d36-e021d6bd2059', 'b1f4b22f-1d2f-4310-856d-d23ce90b5c3a', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('da0e1f05-d73f-4680-aa1d-aeee1341b7b4', 'a994168b-c4e0-4ed6-a7d4-722cb97026d0', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1365000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('7045c6e9-e5bb-4881-bdf4-b0c41f103601', '29720e18-8466-488a-9f7d-fea4268af6a5', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 126000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('1e9ad395-10c3-43e0-b64f-42b02e5c88dc', '726f9b14-6436-4e86-98ba-0c3f6f0449ba', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 2280000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('c3f05f6a-3ee9-4a31-8aac-28f06a32fb5e', '0c7081f9-1815-4b76-8e5b-729534f634d3', '3812ec09-9faa-410d-990b-d86242acd738', 35, 126000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('8ba7c205-a773-40f1-abdf-126691e20400', '1a4203eb-5aeb-4381-977d-b540ca019c02', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1890000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('e30463df-a391-4ef3-acad-8c52bd0b54ba', '4b531288-bbdd-4d56-be98-616cac264c40', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('586851be-b024-46ee-84cf-768a7ae41f87', '0f6ff087-402b-46a9-9d8a-1a5fe238a288', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1640000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('525794db-5d3c-4fbe-841a-ab2d452eaaef', '59721f18-175f-49d7-b514-49b41a7b3074', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 147000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('a2d8d0a5-e047-424e-bc46-eb467a52e630', '9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2170000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('23b2bf15-4f95-431f-aa2e-09acba96c4c8', '63844ce2-cf26-4052-84ed-815b3ec45bd6', '3812ec09-9faa-410d-990b-d86242acd738', 35, 119000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('2a7ff5f2-a184-48c1-b22f-bfed112bc65e', 'f83a15c2-a3ba-4de6-83ef-6c90e5ba0304', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 2200000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('72e50799-8819-4809-9629-dd8083887021', '94be689d-ef5d-4496-a01f-725495939233', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 133000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('797847fc-dcc7-4a76-8874-2889d420d9ff', '6f30aa4c-2428-47cd-aa97-95ef24eda252', '3812ec09-9faa-410d-990b-d86242acd738', 8, 2030000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('1201fd41-b1c4-4ca4-a5d5-c7f09da67846', '0432f31a-95c8-41f6-8dc2-1c13c8448a17', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 35, 112000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('a42628d0-4659-4f7d-84cb-f608ecb319b7', '5bba52fc-a108-4a46-b608-8a32592f4a33', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 8, 1880000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('06a2f000-bab7-4c9a-8fc0-9260ae35b8fd', 'a7d1e750-d328-4e76-8ff4-5101586658c1', '3812ec09-9faa-410d-990b-d86242acd738', 35, 126000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('3baf3b94-4cfa-4db9-8176-df3041748037', 'aa65575d-cdde-4bad-99c6-7f948396f9d4', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1855000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('c3b0f21e-4350-4df8-bb0b-dfb3333be0b8', '5bfcbc85-54db-4941-94a1-a9d39fa22046', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 30, 140000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('d927eef4-0f03-43c0-9feb-868453894bc4', '02b7f857-95be-4724-8d7e-5fde22c79e11', '3812ec09-9faa-410d-990b-d86242acd738', 6, 2440000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('15fb9814-7653-433f-9418-64e21e7fd3a0', '167a39f3-6d8e-496b-8a40-95939f5f647d', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 30, 133000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('a16ee3e6-d5ae-460a-a11f-5bb6a975ca6c', '1c7db1ca-1174-4e45-be6b-4f0265f5651e', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2065000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('f38ec51d-352d-49fd-9892-c4aaf9655e66', '6ffaa546-4ae7-4b14-ad28-833b6c75e9ab', '3812ec09-9faa-410d-990b-d86242acd738', 35, 105000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('690e9810-4182-433b-9e63-ddff0c6cee95', '3fa9c4c5-02ee-426b-8807-e36c06bd96c5', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 8, 1640000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('171c1e76-1e80-45ac-a5f8-dcee78879062', 'e98bc244-a93f-4318-9f61-cad8b93f88f2', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 35, 112000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('fcf74af8-9888-4cc2-87d7-2fc3f42b47da', '84a60c25-b0b6-40e6-accf-63c9047dee8f', '3812ec09-9faa-410d-990b-d86242acd738', 8, 1575000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('ea0b5ebe-8cf8-4552-81f0-fa4e968ae79b', '1ea753c0-a3b1-4ab0-8c1a-bc0e87261bd9', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 40, 98000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('2405817b-9ef8-49a7-94ff-be9a1e3a4adb', '538a7dce-df24-4852-98c3-bad7f2ba8d0a', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 10, 1560000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('674a7434-cd3e-4d25-b793-a108c178a47f', 'c7e76010-9736-4e22-a657-54028521affd', '3812ec09-9faa-410d-990b-d86242acd738', 30, 133000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('1df60454-2a9c-4d96-b00e-c286bbc55fa2', '7813f99a-d4bb-46d4-809e-bdee041d5066', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 6, 2030000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('30602559-691b-44eb-9f6e-ec13ec30bcae', '28dd552d-56f4-4635-8005-500c497ffe94', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 45, 84000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('c43c3760-8852-4913-91e1-86df73805a53', '46a80e2a-3e2f-4bdc-a95c-0ed2c47cb0b5', '3812ec09-9faa-410d-990b-d86242acd738', 12, 600000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('cfe5b593-87aa-46a1-9e91-7a52330399ba', 'df014722-3d8b-4535-90d6-f8606c492660', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 45, 84000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('ba0fce7d-eb07-442c-959f-2d690906ba7f', '98304261-658f-4be0-b31e-dec0f542a182', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 12, 525000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('4b8255bc-a363-46b6-b680-85b9a0c80ddd', 'a1cbdd2c-8543-4e1c-9f21-d2bd42ced89e', '3812ec09-9faa-410d-990b-d86242acd738', 45, 77000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('8dc24d86-8048-4c1f-8984-0893780f8b28', '1d41457a-a808-4c09-9d23-91372205f132', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 50, 59000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('444a6935-5040-43df-b881-2be0482ca6c4', 'c0806f71-9e18-4b07-9c7b-203a7af13b8b', '3812ec09-9faa-410d-990b-d86242acd738', 15, 364000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('d988b127-545f-4faa-bd15-c87fa0f61516', 'c5ad42c0-d646-4b4d-b3d3-d28eeda673b6', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 50, 63000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('2684c37f-68c7-44f1-ab19-cf601a3fc6f9', '53ba95f2-412f-464c-9a4c-aa5cd10b02bc', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 448000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('daf81653-5d27-4aa7-9b4d-57560bf76d30', 'd2759ee7-26df-4c2f-920a-653ecec787e7', '3812ec09-9faa-410d-990b-d86242acd738', 50, 59000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('a2aa7d8a-8fd3-4613-a72c-7e3e4b794fa1', '87b58475-dd42-42ac-bc83-2f29cdb75eba', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 371000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('acedfc31-ed25-4e86-84c0-90775e622d65', '61ab22d5-f4f1-49df-be46-c93ae3fcc610', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 50, 63000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('908e5d16-7168-4caf-980d-6ec1034edce0', '0b332934-2094-49ec-99b4-e15c1522b08d', '3812ec09-9faa-410d-990b-d86242acd738', 15, 440000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('1cc8cdb6-9ac2-433b-867a-4740cd0c2036', '6eb054e4-da49-41c6-97be-3c81634b8e0e', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 30, 154000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('1f22623f-7977-456d-a209-4ab34ccf8c48', '88f591cd-31bd-4094-ac91-88961efea613', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2240000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('276544b1-1a72-49b0-b5e2-4c5f4bc576a4', '826c56eb-c404-4454-bc4d-2045049ce352', '3812ec09-9faa-410d-990b-d86242acd738', 30, 161000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('e608a3b2-cae7-438a-96a8-3ef391c24e15', 'ee0dd5f8-e63e-4f70-a1a9-d9c03182ecd2', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 6, 2640000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('b4abcc95-56aa-4475-ab3c-388016cf6af5', '16fc8f1a-7ccf-48a1-8357-3819c44549a4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 25, 182000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('68871db2-76dd-4771-ad1f-fd413253d952', '98c1190b-fecf-40c4-b791-a43035f7fbac', '3812ec09-9faa-410d-990b-d86242acd738', 5, 2940000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('dda0504c-d57f-4871-8549-b1656052f826', '5b865f11-e753-4255-9ecc-07e2c75d34e0', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 294000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('e5893608-4538-4a5e-958a-6ed74618926c', 'ac17dfa5-3999-4d7d-bf5d-ee186d1ba345', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 3, 6240000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('2b157e22-8685-482f-b54b-d5e26e57c86d', '70c4fec0-a59d-4a46-b5a8-9a9299b2f15a', '3812ec09-9faa-410d-990b-d86242acd738', 20, 245000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('b4ff2404-4b29-4819-b77e-c1910d6c12e6', 'a30f2f48-62be-4476-a635-b814d145ca9b', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 4, 3640000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('83634ede-71c1-46cf-92b2-62b0d0b9ff56', 'c202e494-b34f-4113-9520-c3276beac3b4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 20, 224000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('c8699ce5-483a-4450-87cb-33dae48830f6', '65642367-30d4-468d-9968-08b9e078f003', '3812ec09-9faa-410d-990b-d86242acd738', 4, 4640000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('24de3e5e-c84c-4dd8-90d3-6ac6372c414e', '9f0edae9-9dab-4400-babd-a02009c0ecc6', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 25, 161000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('189f5387-8639-43a2-862e-16a88ee66d81', 'ba8fe3c2-c0c1-4510-9e01-f025a6473614', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 6, 2380000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('64e0dbef-82fe-4ce4-bb8e-3453c79b106b', 'b714f5be-eeee-4574-8522-789a781aef48', '3812ec09-9faa-410d-990b-d86242acd738', 20, 203000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('9c88096f-895e-4cbd-b433-9d1e8c446a93', '4c9f6c90-3b20-4923-bd97-b5f186f277b5', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 4, 3920000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('df18100c-b562-464f-b5f4-1d4836714a2d', '197d6f0a-1951-428d-b0c0-ad329fb11b11', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 238000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('ffa679ac-0612-4530-9a37-e149dade53d0', '090fda3b-81d0-46db-bb76-0a1d849e7ca5', '3812ec09-9faa-410d-990b-d86242acd738', 3, 4340000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('52cc44cf-ade8-4e9f-b3de-5590901e267c', '5f41bb46-c8b4-47be-b8f2-2a32fd3da750', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 15, 231000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('188ca5fe-7960-4a0b-8a12-f9a60b55f589', '840e24e8-9175-45ce-ae77-c1e740d076d4', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 3, 5520000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('117cccf3-3bc1-4436-a0b4-9e541a95cab4', 'b0232984-11bc-4382-a327-b06038efd048', '3812ec09-9faa-410d-990b-d86242acd738', 15, 245000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('3311c10d-b89f-4a68-959c-89b9b84aec6b', 'def96785-312a-421c-8043-c260fd8cdb54', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 3, 5040000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('45f624ea-cc41-46fe-9e10-e93fe42e9bc2', '9ee3b023-2849-4679-b121-cc904d13f6b5', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 15, 252000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('643e39bc-96eb-42c4-9281-aa35e3dc8874', '72588af2-465c-41fa-a002-50cfbfd38f89', '3812ec09-9faa-410d-990b-d86242acd738', 3, 6000000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('b535fa7d-f9d2-4aaa-bcc5-2555bf54ced0', '8959b4dc-0c94-454c-8a51-3b669a8a7af1', '5bc75e8a-e676-4b46-824a-bc2bd677dd43', 20, 210000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');
INSERT INTO public.inventory_receipts (id, variant_id, supplier_id, quantity, purchase_price, note, created_by, created_at) VALUES ('40419a93-7ee0-4f9f-8d51-c1fe7cb961df', 'ac6619af-49ed-4766-a02e-b687f0cef739', 'df5afee4-d5b2-436d-b26f-c6c1576e503a', 4, 3920000.00, 'Nhập hàng đầu kỳ', 'df3359b3-2983-4a07-b202-b19307025eab', '2026-05-20 02:00:00');


--
-- Data for Name: invoices; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('fd44db53-c61a-41cd-83f3-7dfa507a5026', 'HD625700001', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'DH625700001', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'Khách Hàng Một', '0900000011', 'khach1@perfume.test', '12 Đường Mẫu, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', '[{"productId":"0d012afb-33d6-4314-8e5e-d9a777aba5da","variantId":"e7502d99-03fb-4a74-bc71-5318bd55badf","productName":"Dior Sauvage EDP","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"DIOR-SAUVAGE-EDP-FULL-100ML","quantity":1,"unitPrice":3200000,"totalPrice":3200000},{"productId":"a9bb2f0e-fcce-4ebc-a1f6-d766c966a796","variantId":"c0d3c5fe-2007-49af-8573-d88c9a86d842","productName":"YSL Y","variantName":"Dung tích: 5ml (Chiết)","sku":"YSL-Y-5ML","quantity":2,"unitPrice":190000,"totalPrice":380000}]', 3580000.00, 0.00, 30000.00, 3610000.00, NULL, 'cod', 'unpaid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-06-05 05:15:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('9df9087d-9e37-4faa-8d07-3b73fe90002c', 'HD790000002', '92489388-1387-428a-a435-ee0888556276', 'DH790000002', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'Khách Hàng Hai', '0900000012', 'khach2@perfume.test', '34 Đường Thử Nghiệm, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', '[{"productId":"2a5ed441-95b4-45ec-9a48-904f1bf30620","variantId":"9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927","productName":"Chanel Coco Mademoiselle","variantName":"Dung tích: Full 50ml (Chính hãng)","sku":"CHANEL-COCO-MADEMOISELLE-FULL-50ML","quantity":1,"unitPrice":3100000,"totalPrice":3100000}]', 3100000.00, 0.00, 30000.00, 3130000.00, NULL, 'bank_transfer', 'paid', 'issued', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'Nhân viên Bán hàng 2', '2026-06-18 16:40:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('a87261c9-6654-4dd8-a2b8-32a2bb13ca61', 'HD051500003', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'DH051500003', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Khách Hàng Ba', '0900000013', 'khach3@perfume.test', '56 Đường Minh Hoạ, Phường Hải Châu 1, Quận Hải Châu, Đà Nẵng', '[{"productId":"3e141ef1-70ed-4487-8b3b-00ee77b958a4","variantId":"718d42f3-2d7d-412d-a3c3-80dca0fd26b7","productName":"Versace Pour Homme","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"VERSACE-POUR-HOMME-FULL-100ML","quantity":1,"unitPrice":2150000,"totalPrice":2150000},{"productId":"dd64372b-6cc6-4303-8b08-0c2c128a4d65","variantId":"f1285350-67c4-45e9-884d-dc18c27e7504","productName":"Khadlaj Snow","variantName":"Dung tích: 5ml (Chiết)","sku":"KHADLAJ-SNOW-5ML","quantity":3,"unitPrice":90000,"totalPrice":270000}]', 2420000.00, 100000.00, 30000.00, 2350000.00, 'SAVE10', 'cod', 'unpaid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-07-03 07:05:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('8e4f1476-884a-4585-a122-8c391105d1d6', 'HD905800005', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'DH905800005', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'Khách Hàng Bốn', '0900000014', 'khach4@perfume.test', '78 Đường Ví Dụ, Phường Tân An, Quận Ninh Kiều, Cần Thơ', '[{"productId":"b1d68c46-2f8d-4ea5-af28-934ed34ee8c6","variantId":"a30f2f48-62be-4476-a635-b814d145ca9b","productName":"Le Labo Santal 33","variantName":"Dung tích: Full 50ml (Chính hãng)","sku":"LE-LABO-SANTAL-33-FULL-50ML","quantity":1,"unitPrice":5200000,"totalPrice":5200000}]', 5200000.00, 0.00, 30000.00, 5230000.00, NULL, 'vnpay', 'paid', 'issued', NULL, NULL, '2026-07-24 15:16:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('a7263a90-284e-4791-ba63-dd8773e73b19', 'HD634200006', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'DH634200006', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'Khách Hàng Hai', '0900000012', 'khach2@perfume.test', '34 Đường Thử Nghiệm, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', '[{"productId":"6a932beb-a37d-4912-930e-c1c4af62fb8f","variantId":"6f30aa4c-2428-47cd-aa97-95ef24eda252","productName":"YSL Black Opium","variantName":"Dung tích: Full 90ml (Chính hãng)","sku":"YSL-BLACK-OPIUM-FULL-90ML","quantity":1,"unitPrice":2900000,"totalPrice":2900000},{"productId":"f0ec8fce-7b09-4e68-8751-246df9ec6309","variantId":"a7d1e750-d328-4e76-8ff4-5101586658c1","productName":"Gucci Bloom","variantName":"Dung tích: 5ml (Chiết)","sku":"GUCCI-BLOOM-5ML","quantity":2,"unitPrice":180000,"totalPrice":360000}]', 3260000.00, 0.00, 30000.00, 3290000.00, NULL, 'cod', 'unpaid', 'issued', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'Nhân viên Bán hàng 2', '2026-08-02 04:30:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('1ef74331-c537-4be2-85ae-c807cb385c93', 'HD441500007', '75c5a886-fe70-4b56-9325-dc7088ba421b', 'DH441500007', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Khách Hàng Ba', '0900000013', 'khach3@perfume.test', '56 Đường Minh Hoạ, Phường Hải Châu 1, Quận Hải Châu, Đà Nẵng', '[{"productId":"90dd33e5-cce3-4294-b3ac-13c703d2fb5f","variantId":"65642367-30d4-468d-9968-08b9e078f003","productName":"Tom Ford Oud Wood","variantName":"Dung tích: Full 50ml (Chính hãng)","sku":"TOM-FORD-OUD-WOOD-FULL-50ML","quantity":1,"unitPrice":5800000,"totalPrice":5800000}]', 5800000.00, 0.00, 30000.00, 5830000.00, NULL, 'cod', 'unpaid', 'void', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-08-11 12:45:00', '2026-08-12 10:45:00', 'Khách không nghe máy khi xác nhận giao hàng');
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('605bffd4-2108-46b4-a12c-0d459f5f9cf8', 'HD799600008', '95212493-81ce-42bf-84ea-409400971d73', 'DH799600008', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'Khách Hàng Bốn', '0900000014', 'khach4@perfume.test', '78 Đường Ví Dụ, Phường Tân An, Quận Ninh Kiều, Cần Thơ', '[{"productId":"ab9e1fa3-f2db-4a40-9987-27b9b10f70d0","variantId":"5b865f11-e753-4255-9ecc-07e2c75d34e0","productName":"Maison Francis Kurkdjian Baccarat Rouge 540","variantName":"Dung tích: 5ml (Chiết)","sku":"MAISON-FRANCIS-KURKDJIAN-BACCARAT-ROUGE-540-5ML","quantity":2,"unitPrice":420000,"totalPrice":840000},{"productId":"0d012afb-33d6-4314-8e5e-d9a777aba5da","variantId":"48161625-7520-414e-88f5-76904fd43bf1","productName":"Dior Sauvage EDP","variantName":"Dung tích: 5ml (Chiết)","sku":"DIOR-SAUVAGE-EDP-5ML","quantity":3,"unitPrice":180000,"totalPrice":540000}]', 1380000.00, 0.00, 30000.00, 1410000.00, NULL, 'bank_transfer', 'paid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-08-27 06:00:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('1f3988f4-6cc0-417b-b366-0e33db1e2b9d', 'HD524700009', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'DH524700009', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'Khách Hàng Một', '0900000011', 'khach1@perfume.test', '12 Đường Mẫu, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', '[{"productId":"d43c066e-9657-4b5f-9b20-68fe20812470","variantId":"5bba52fc-a108-4a46-b608-8a32592f4a33","productName":"Lancôme La Vie Est Belle","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"LANCOME-LA-VIE-EST-BELLE-FULL-100ML","quantity":1,"unitPrice":2350000,"totalPrice":2350000}]', 2350000.00, 50000.00, 30000.00, 2330000.00, 'GIAM50K', 'cod', 'unpaid', 'issued', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'Nhân viên Bán hàng 2', '2026-09-04 15:25:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('94b2e6b8-1b31-4b32-a4a5-4decacfc8c5b', 'HD391000011', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'DH391000011', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Khách Hàng Ba', '0900000013', 'khach3@perfume.test', '56 Đường Minh Hoạ, Phường Hải Châu 1, Quận Hải Châu, Đà Nẵng', '[{"productId":"0d012afb-33d6-4314-8e5e-d9a777aba5da","variantId":"e7502d99-03fb-4a74-bc71-5318bd55badf","productName":"Dior Sauvage EDP","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"DIOR-SAUVAGE-EDP-FULL-100ML","quantity":1,"unitPrice":3200000,"totalPrice":3200000},{"productId":"56acb014-ad59-41fb-8a36-048b17ef0c4f","variantId":"6ebcfb96-4f86-40a9-b763-59d92672cd6c","productName":"Marwa","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"MARWA-FULL-100ML","quantity":1,"unitPrice":520000,"totalPrice":520000}]', 3720000.00, 0.00, 30000.00, 3750000.00, NULL, 'cod', 'unpaid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-09-26 05:50:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('3ccbdbea-142c-4908-98d2-60307bb1ab5e', 'HD297300012', '705f2d06-60d5-4a16-97dc-40cdeedeb5ef', 'DH297300012', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'Khách Hàng Bốn', '0900000014', 'khach4@perfume.test', '78 Đường Ví Dụ, Phường Tân An, Quận Ninh Kiều, Cần Thơ', '[{"productId":"8f206d54-f1e1-47c7-8b95-00b9c8685c23","variantId":"72588af2-465c-41fa-a002-50cfbfd38f89","productName":"Xerjoff Naxos","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"XERJOFF-NAXOS-FULL-100ML","quantity":1,"unitPrice":7500000,"totalPrice":7500000}]', 7500000.00, 0.00, 30000.00, 7530000.00, NULL, 'bank_transfer', 'paid', 'void', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'Nhân viên Bán hàng 2', '2026-10-06 17:35:00', '2026-10-07 15:35:00', 'Hàng bị vỡ khi đóng gói, hoàn tiền cho khách');
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('63536052-177f-4e58-a762-544d724fe1af', 'HD964800013', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'DH964800013', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'Khách Hàng Một', '0900000011', 'khach1@perfume.test', '12 Đường Mẫu, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', '[{"productId":"0d012afb-33d6-4314-8e5e-d9a777aba5da","variantId":"48161625-7520-414e-88f5-76904fd43bf1","productName":"Dior Sauvage EDP","variantName":"Dung tích: 5ml (Chiết)","sku":"DIOR-SAUVAGE-EDP-5ML","quantity":4,"unitPrice":180000,"totalPrice":720000},{"productId":"a588c546-1a3d-4764-bbb6-52ae40a7d5ea","variantId":"642e36a9-792d-46d4-8b37-4027d1186d95","productName":"Armaf Suits","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"ARMAF-SUITS-FULL-100ML","quantity":1,"unitPrice":600000,"totalPrice":600000}]', 1320000.00, 0.00, 30000.00, 1350000.00, NULL, 'cod', 'unpaid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-10-14 11:00:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('20f9c87a-2124-48da-8ccf-4a38737c4fcc', 'HD164500014', 'bec44351-6499-4f96-981c-a971138c06be', 'DH164500014', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'Khách Hàng Hai', '0900000012', 'khach2@perfume.test', '34 Đường Thử Nghiệm, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', '[{"productId":"6a932beb-a37d-4912-930e-c1c4af62fb8f","variantId":"94be689d-ef5d-4496-a01f-725495939233","productName":"YSL Black Opium","variantName":"Dung tích: 5ml (Chiết)","sku":"YSL-BLACK-OPIUM-5ML","quantity":2,"unitPrice":190000,"totalPrice":380000},{"productId":"56acb014-ad59-41fb-8a36-048b17ef0c4f","variantId":"6ebcfb96-4f86-40a9-b763-59d92672cd6c","productName":"Marwa","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"MARWA-FULL-100ML","quantity":1,"unitPrice":520000,"totalPrice":520000}]', 900000.00, 90000.00, 30000.00, 840000.00, 'SAVE10', 'vnpay', 'paid', 'issued', NULL, NULL, '2026-10-28 05:21:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('fb929f88-1f1b-40ce-b100-59a7dc7eabee', 'HD021600015', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'DH021600015', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Khách Hàng Ba', '0900000013', 'khach3@perfume.test', '56 Đường Minh Hoạ, Phường Hải Châu 1, Quận Hải Châu, Đà Nẵng', '[{"productId":"fba1ebd8-aa82-4a9f-8736-8ff80d633e36","variantId":"73798df9-fc8d-4b86-a082-2c3c56588d07","productName":"Chanel Bleu de Chanel EDP","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"CHANEL-BLEU-DE-CHANEL-EDP-FULL-100ML","quantity":1,"unitPrice":3400000,"totalPrice":3400000}]', 3400000.00, 0.00, 30000.00, 3430000.00, NULL, 'cod', 'unpaid', 'issued', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'Nhân viên Bán hàng 2', '2026-11-07 06:20:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('e7666dca-3e1f-495e-b0dc-0508acf68ded', 'HD996300016', '070b420d-91e4-408e-af35-20835da1b63d', 'DH996300016', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'Khách Hàng Bốn', '0900000014', 'khach4@perfume.test', '78 Đường Ví Dụ, Phường Tân An, Quận Ninh Kiều, Cần Thơ', '[{"productId":"f851d448-b28d-49b0-a685-9c4c0bd562c2","variantId":"ba8fe3c2-c0c1-4510-9e01-f025a6473614","productName":"Jo Malone Wood Sage & Sea Salt","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"JO-MALONE-WOOD-SAGE-SEA-SALT-FULL-100ML","quantity":1,"unitPrice":3400000,"totalPrice":3400000}]', 3400000.00, 0.00, 30000.00, 3430000.00, NULL, 'bank_transfer', 'paid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-11-18 13:05:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('3735fe87-6d98-497e-9759-4ccd49cf6132', 'HD226100017', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'DH226100017', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'Khách Hàng Một', '0900000011', 'khach1@perfume.test', '12 Đường Mẫu, Phường Dịch Vọng, Quận Cầu Giấy, Hà Nội', '[{"productId":"0bcd63ed-b433-440d-b46b-bb916da36e69","variantId":"538a7dce-df24-4852-98c3-bad7f2ba8d0a","productName":"Versace Bright Crystal","variantName":"Dung tích: Full 90ml (Chính hãng)","sku":"VERSACE-BRIGHT-CRYSTAL-FULL-90ML","quantity":1,"unitPrice":1950000,"totalPrice":1950000},{"productId":"a9bb2f0e-fcce-4ebc-a1f6-d766c966a796","variantId":"420c3b4d-65b1-4309-88f3-09e597a97cc2","productName":"YSL Y","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"YSL-Y-FULL-100ML","quantity":1,"unitPrice":2950000,"totalPrice":2950000}]', 4900000.00, 0.00, 30000.00, 4930000.00, NULL, 'cod', 'unpaid', 'issued', '4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'Nhân viên Bán hàng 2', '2026-11-21 04:55:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('6d1dd310-62f7-44bd-a4c5-f392c612d47f', 'HD506000018', 'e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'DH506000018', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'Khách Hàng Hai', '0900000012', 'khach2@perfume.test', '34 Đường Thử Nghiệm, Phường Bến Nghé, Quận 1, TP. Hồ Chí Minh', '[{"productId":"c83a918e-66e7-405e-ad0c-71fbfc94da2d","variantId":"e1c18f00-94cd-48d3-9628-6ebef61f0f3b","productName":"Narciso Rodriguez Musc Noir Rose","variantName":"Dung tích: Full 90ml (Chính hãng)","sku":"NARCISO-RODRIGUEZ-MUSC-NOIR-ROSE-FULL-90ML","quantity":1,"unitPrice":2750000,"totalPrice":2750000}]', 2750000.00, 0.00, 30000.00, 2780000.00, NULL, 'cod', 'unpaid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-11-24 10:40:00', NULL, NULL);
INSERT INTO public.invoices (id, invoice_number, order_id, order_number, customer_id, customer_name, customer_phone, customer_email, customer_address, items, subtotal, discount, shipping_fee, total, voucher_code, payment_method, payment_status, status, issued_by, issued_by_name, issued_at, voided_at, void_reason) VALUES ('d6d4dda4-8d13-48fc-bd7f-6faae72e7c4c', 'HD660200019', '507e51e0-e5aa-4a4d-bd17-9ee4b2c09901', 'DH660200019', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Khách Hàng Ba', '0900000013', 'khach3@perfume.test', '56 Đường Minh Hoạ, Phường Hải Châu 1, Quận Hải Châu, Đà Nẵng', '[{"productId":"bc11612d-1515-4952-bf4c-515c9b4dbcdd","variantId":"e8a84fed-58c8-4bac-9b7d-53f16ba302df","productName":"Mont Blanc Explorer","variantName":"Dung tích: Full 100ml (Chính hãng)","sku":"MONT-BLANC-EXPLORER-FULL-100ML","quantity":1,"unitPrice":2250000,"totalPrice":2250000}]', 2250000.00, 0.00, 30000.00, 2280000.00, NULL, 'cod', 'unpaid', 'issued', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Nhân viên Bán hàng 1', '2026-11-26 05:30:00', NULL, NULL);


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.notifications (id, user_id, title, body, is_read, created_at) VALUES ('c79edfc8-7346-4779-8029-ab366eb7ffc9', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'Chào mừng bạn đến với cửa hàng', 'Nhập mã SAVE10 để được giảm 10%.', true, '2026-06-01 03:05:00');
INSERT INTO public.notifications (id, user_id, title, body, is_read, created_at) VALUES ('5a7e840d-c9cc-46a4-8356-99246ad30496', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Đơn hàng đã được duyệt', 'Đơn hàng của bạn đang được chuẩn bị.', false, '2026-11-26 05:30:00');
INSERT INTO public.notifications (id, user_id, title, body, is_read, created_at) VALUES ('9bfb92d9-ab6f-4d96-b805-013a364efdbb', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'Có đơn hàng mới cần duyệt', 'Vui lòng kiểm tra danh sách đơn chờ duyệt.', false, '2026-11-29 04:46:00');
INSERT INTO public.notifications (id, user_id, title, body, is_read, created_at) VALUES ('2833fbf3-ea77-4bc4-9308-996da2a6a0dd', 'df3359b3-2983-4a07-b202-b19307025eab', 'Sản phẩm hết hàng', 'Một biến thể đã hết hàng, cần nhập thêm.', false, '2026-11-27 01:00:00');


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('37abf149-5626-4942-af14-44884d2fefce', '15f5e8cd-f563-4219-bfc7-a3667d81597b', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'e7502d99-03fb-4a74-bc71-5318bd55badf', 'Dung tích: Full 100ml (Chính hãng)', 'DIOR-SAUVAGE-EDP-FULL-100ML', 'Dior Sauvage EDP', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 1, 3200000.00, 3200000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('0b13f6d0-6456-4a8f-ace9-c5ecb74fb119', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', 'c0d3c5fe-2007-49af-8573-d88c9a86d842', 'Dung tích: 5ml (Chiết)', 'YSL-Y-5ML', 'YSL Y', 'https://placehold.co/600x800?text=YSL%20Y', 2, 190000.00, 380000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('9f232510-044e-40b8-8711-291192daf6cd', '92489388-1387-428a-a435-ee0888556276', '2a5ed441-95b4-45ec-9a48-904f1bf30620', '9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927', 'Dung tích: Full 50ml (Chính hãng)', 'CHANEL-COCO-MADEMOISELLE-FULL-50ML', 'Chanel Coco Mademoiselle', 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', 1, 3100000.00, 3100000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('e296676e-edb0-46d3-a64e-7498481bcd6b', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', '718d42f3-2d7d-412d-a3c3-80dca0fd26b7', 'Dung tích: Full 100ml (Chính hãng)', 'VERSACE-POUR-HOMME-FULL-100ML', 'Versace Pour Homme', 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', 1, 2150000.00, 2150000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('fcbda6bd-dfb5-47a2-9b1f-923588f5f780', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', 'f1285350-67c4-45e9-884d-dc18c27e7504', 'Dung tích: 5ml (Chiết)', 'KHADLAJ-SNOW-5ML', 'Khadlaj Snow', 'https://placehold.co/600x800?text=Khadlaj%20Snow', 3, 90000.00, 270000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('994f7afb-6b27-4eaf-a85a-abdca4673e09', '4f2fd340-3790-4311-a8d5-ae42cf02c690', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', 'c05f6cce-30db-4a85-a49e-aff70fae8e11', 'Dung tích: 5ml (Chiết)', 'CREED-AVENTUS-5ML', 'Creed Aventus', 'https://placehold.co/600x800?text=Creed%20Aventus', 2, 350000.00, 700000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('d67c570c-09c6-4930-8414-8ac6abe84df8', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'a30f2f48-62be-4476-a635-b814d145ca9b', 'Dung tích: Full 50ml (Chính hãng)', 'LE-LABO-SANTAL-33-FULL-50ML', 'Le Labo Santal 33', 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', 1, 5200000.00, 5200000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('512294f6-3cda-438f-8d9c-cca91d3b5517', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', '6a932beb-a37d-4912-930e-c1c4af62fb8f', '6f30aa4c-2428-47cd-aa97-95ef24eda252', 'Dung tích: Full 90ml (Chính hãng)', 'YSL-BLACK-OPIUM-FULL-90ML', 'YSL Black Opium', 'https://placehold.co/600x800?text=YSL%20Black%20Opium', 1, 2900000.00, 2900000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('aa721a69-97c5-4543-8555-5e7a13f76e96', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', 'a7d1e750-d328-4e76-8ff4-5101586658c1', 'Dung tích: 5ml (Chiết)', 'GUCCI-BLOOM-5ML', 'Gucci Bloom', 'https://placehold.co/600x800?text=Gucci%20Bloom', 2, 180000.00, 360000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('e6fbf30e-e269-4704-a73f-d95a5cb30d5f', '75c5a886-fe70-4b56-9325-dc7088ba421b', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', '65642367-30d4-468d-9968-08b9e078f003', 'Dung tích: Full 50ml (Chính hãng)', 'TOM-FORD-OUD-WOOD-FULL-50ML', 'Tom Ford Oud Wood', 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', 1, 5800000.00, 5800000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('a6f198a5-d13b-42ee-b0f0-7707d4507365', '95212493-81ce-42bf-84ea-409400971d73', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', '5b865f11-e753-4255-9ecc-07e2c75d34e0', 'Dung tích: 5ml (Chiết)', 'MAISON-FRANCIS-KURKDJIAN-BACCARAT-ROUGE-540-5ML', 'Maison Francis Kurkdjian Baccarat Rouge 540', 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', 2, 420000.00, 840000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('d6643f3f-f7f1-4c18-bffc-ea91440f580f', '95212493-81ce-42bf-84ea-409400971d73', '0d012afb-33d6-4314-8e5e-d9a777aba5da', '48161625-7520-414e-88f5-76904fd43bf1', 'Dung tích: 5ml (Chiết)', 'DIOR-SAUVAGE-EDP-5ML', 'Dior Sauvage EDP', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 3, 180000.00, 540000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('da0e45d0-20b9-4744-844c-cc8cac1b7d83', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'd43c066e-9657-4b5f-9b20-68fe20812470', '5bba52fc-a108-4a46-b608-8a32592f4a33', 'Dung tích: Full 100ml (Chính hãng)', 'LANCOME-LA-VIE-EST-BELLE-FULL-100ML', 'Lancôme La Vie Est Belle', 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', 1, 2350000.00, 2350000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('0f137263-6358-418b-b0ca-bdd5dc859f8e', '49fe8bb4-6312-459d-af9d-bb5ec72e021d', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', '84a60c25-b0b6-40e6-accf-63c9047dee8f', 'Dung tích: Full 100ml (Chính hãng)', 'BURBERRY-HER-FULL-100ML', 'Burberry Her', 'https://placehold.co/600x800?text=Burberry%20Her', 1, 2250000.00, 2250000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('81b1b94a-7247-44c3-b8c6-59af3ddb199b', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'e7502d99-03fb-4a74-bc71-5318bd55badf', 'Dung tích: Full 100ml (Chính hãng)', 'DIOR-SAUVAGE-EDP-FULL-100ML', 'Dior Sauvage EDP', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 1, 3200000.00, 3200000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('74560678-7da4-4128-8194-3e72e5d7b48e', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', '56acb014-ad59-41fb-8a36-048b17ef0c4f', '6ebcfb96-4f86-40a9-b763-59d92672cd6c', 'Dung tích: Full 100ml (Chính hãng)', 'MARWA-FULL-100ML', 'Marwa', 'https://placehold.co/600x800?text=Marwa', 1, 520000.00, 520000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('be01cea5-9911-4a45-9d23-98d703a1dc34', '705f2d06-60d5-4a16-97dc-40cdeedeb5ef', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', '72588af2-465c-41fa-a002-50cfbfd38f89', 'Dung tích: Full 100ml (Chính hãng)', 'XERJOFF-NAXOS-FULL-100ML', 'Xerjoff Naxos', 'https://placehold.co/600x800?text=Xerjoff%20Naxos', 1, 7500000.00, 7500000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('07e23ba8-9766-4479-ac23-7359ce871482', '38e6dcee-6513-4d0b-a821-9c47513eecd2', '0d012afb-33d6-4314-8e5e-d9a777aba5da', '48161625-7520-414e-88f5-76904fd43bf1', 'Dung tích: 5ml (Chiết)', 'DIOR-SAUVAGE-EDP-5ML', 'Dior Sauvage EDP', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 4, 180000.00, 720000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('7a7402de-3cb0-4588-b1af-a2cc81a92037', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', '642e36a9-792d-46d4-8b37-4027d1186d95', 'Dung tích: Full 100ml (Chính hãng)', 'ARMAF-SUITS-FULL-100ML', 'Armaf Suits', 'https://placehold.co/600x800?text=Armaf%20Suits', 1, 600000.00, 600000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('1c8ccf42-3bfa-4164-8c8b-2c2ea8d976f3', 'bec44351-6499-4f96-981c-a971138c06be', '6a932beb-a37d-4912-930e-c1c4af62fb8f', '94be689d-ef5d-4496-a01f-725495939233', 'Dung tích: 5ml (Chiết)', 'YSL-BLACK-OPIUM-5ML', 'YSL Black Opium', 'https://placehold.co/600x800?text=YSL%20Black%20Opium', 2, 190000.00, 380000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('009be2d3-0e8c-498c-8af1-c261398726be', 'bec44351-6499-4f96-981c-a971138c06be', '56acb014-ad59-41fb-8a36-048b17ef0c4f', '6ebcfb96-4f86-40a9-b763-59d92672cd6c', 'Dung tích: Full 100ml (Chính hãng)', 'MARWA-FULL-100ML', 'Marwa', 'https://placehold.co/600x800?text=Marwa', 1, 520000.00, 520000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('a3e687e1-fc54-4938-a4b6-0ba21087b45b', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', '73798df9-fc8d-4b86-a082-2c3c56588d07', 'Dung tích: Full 100ml (Chính hãng)', 'CHANEL-BLEU-DE-CHANEL-EDP-FULL-100ML', 'Chanel Bleu de Chanel EDP', 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', 1, 3400000.00, 3400000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('240990fc-75a6-49ec-9489-25d031756a1c', '070b420d-91e4-408e-af35-20835da1b63d', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', 'ba8fe3c2-c0c1-4510-9e01-f025a6473614', 'Dung tích: Full 100ml (Chính hãng)', 'JO-MALONE-WOOD-SAGE-SEA-SALT-FULL-100ML', 'Jo Malone Wood Sage & Sea Salt', 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', 1, 3400000.00, 3400000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('2c208e35-89ab-473a-b799-d0275aa7eaec', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', '0bcd63ed-b433-440d-b46b-bb916da36e69', '538a7dce-df24-4852-98c3-bad7f2ba8d0a', 'Dung tích: Full 90ml (Chính hãng)', 'VERSACE-BRIGHT-CRYSTAL-FULL-90ML', 'Versace Bright Crystal', 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', 1, 1950000.00, 1950000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('7468f6f4-732c-46a9-a231-73b4faedb1d0', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', '420c3b4d-65b1-4309-88f3-09e597a97cc2', 'Dung tích: Full 100ml (Chính hãng)', 'YSL-Y-FULL-100ML', 'YSL Y', 'https://placehold.co/600x800?text=YSL%20Y', 1, 2950000.00, 2950000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('87778829-6688-4e2c-838a-19f7f2345210', 'e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', 'e1c18f00-94cd-48d3-9628-6ebef61f0f3b', 'Dung tích: Full 90ml (Chính hãng)', 'NARCISO-RODRIGUEZ-MUSC-NOIR-ROSE-FULL-90ML', 'Narciso Rodriguez Musc Noir Rose', 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', 1, 2750000.00, 2750000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('7cddb47e-c937-4efa-bd2d-2de8cacad099', '507e51e0-e5aa-4a4d-bd17-9ee4b2c09901', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'e8a84fed-58c8-4bac-9b7d-53f16ba302df', 'Dung tích: Full 100ml (Chính hãng)', 'MONT-BLANC-EXPLORER-FULL-100ML', 'Mont Blanc Explorer', 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', 1, 2250000.00, 2250000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('72fa60c6-a3bd-4667-bdce-af8c1daf66b1', '7280d3fa-4270-4d9d-ac3b-eec60fddb808', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', 'b714f5be-eeee-4574-8522-789a781aef48', 'Dung tích: 5ml (Chiết)', 'BYREDO-GYPSY-WATER-5ML', 'Byredo Gypsy Water', 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', 2, 290000.00, 580000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('bffab3fa-49f9-4675-8a5f-4df79666c663', '7280d3fa-4270-4d9d-ac3b-eec60fddb808', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'e7502d99-03fb-4a74-bc71-5318bd55badf', 'Dung tích: Full 100ml (Chính hãng)', 'DIOR-SAUVAGE-EDP-FULL-100ML', 'Dior Sauvage EDP', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 1, 3200000.00, 3200000.00);
INSERT INTO public.order_items (id, order_id, product_id, variant_id, variant_name, sku, product_name, product_image, quantity, unit_price, total_price) VALUES ('9772d911-9b17-4a91-bee9-5ad4e8b47b11', '86abde1d-10ec-42ed-9e34-3eb6144cb286', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', 'ac6619af-49ed-4766-a02e-b687f0cef739', 'Dung tích: Full 125ml (Chính hãng)', 'PARFUMS-DE-MARLY-LAYTON-FULL-125ML', 'Parfums de Marly Layton', 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', 1, 5600000.00, 5600000.00);


--
-- Data for Name: order_status_history; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('7542efc1-2838-4a81-aacc-10b68b9980a4', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'pending', 'Đơn hàng đã được tạo', '2026-06-05 02:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('c2ed3907-0c88-4b04-9cc5-56482113143e', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'confirmed', 'Đơn hàng đã được duyệt', '2026-06-05 05:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('ddab622f-6353-46fc-8a24-de65967ef83c', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'processing', 'Đơn hàng đang được đóng gói', '2026-06-05 22:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('0af57ce2-5aea-40a5-ba4d-054d1efb8f43', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-06-06 08:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('4eb99d76-fd85-4553-8082-2c71962d3ebd', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'delivered', 'Giao hàng thành công', '2026-06-08 08:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('22f0a2ce-948a-47eb-a50d-3544d65dbe99', '92489388-1387-428a-a435-ee0888556276', 'pending', 'Đơn hàng đã được tạo', '2026-06-18 13:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('d0af5112-ed9c-48ac-9a58-ccfbbe2434f0', '92489388-1387-428a-a435-ee0888556276', 'confirmed', 'Thanh toán thành công — đơn hàng được duyệt tự động', '2026-06-18 16:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('7693c94d-b74d-4822-aa15-f1bdb9bdcafd', '92489388-1387-428a-a435-ee0888556276', 'processing', 'Đơn hàng đang được đóng gói', '2026-06-19 09:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('8f8d68d4-16c2-444e-bc01-a981f111ec6d', '92489388-1387-428a-a435-ee0888556276', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-06-19 19:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('2a169134-1330-4547-8815-c13a9a32f151', '92489388-1387-428a-a435-ee0888556276', 'delivered', 'Giao hàng thành công', '2026-06-21 19:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('6f9d4848-3ccf-44b2-8618-e3611b1c53d7', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'pending', 'Đơn hàng đã được tạo', '2026-07-03 04:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('a2c499e7-d9b5-46ce-ad95-4d755ef88719', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'confirmed', 'Đơn hàng đã được duyệt', '2026-07-03 07:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('1e119c3e-e83d-4eb3-854a-9c37514f12c8', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'processing', 'Đơn hàng đang được đóng gói', '2026-07-04 00:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('ae405645-edb4-4f3e-9f67-952a000b66a5', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-07-04 10:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('2108d2af-9c68-41ca-8e6d-4c66ea949f4b', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'delivered', 'Giao hàng thành công', '2026-07-06 10:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('8e3daf4a-cd8b-4b59-8078-8572ad875904', '4f2fd340-3790-4311-a8d5-ae42cf02c690', 'pending', 'Đơn hàng đã được tạo', '2026-07-12 07:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('ce0d43ea-4088-4f30-9dc8-28c20fcd8ece', '4f2fd340-3790-4311-a8d5-ae42cf02c690', 'cancelled', 'Khách đổi ý, đặt nhầm dung tích', '2026-07-12 09:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('314eedc1-59db-4f6b-98fe-25b6cdcaf8fe', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'pending', 'Đơn hàng đã được tạo', '2026-07-24 15:10:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('f9b3feac-17c9-4716-917a-e9dc914c8601', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'confirmed', 'Thanh toán thành công — đơn hàng được duyệt tự động', '2026-07-24 15:16:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('20fb3f19-bd11-4821-98ce-9e9f15507f81', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'processing', 'Đơn hàng đang được đóng gói', '2026-07-25 11:10:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('746805b1-a7ae-4a97-8fd6-2fc21c95282a', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-07-25 21:10:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('dbdef8c6-85d4-4913-9b0c-37da86bf40d4', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'delivered', 'Giao hàng thành công', '2026-07-27 21:10:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('4bd74fd0-a2d9-47d8-852e-8a129ae04179', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'pending', 'Đơn hàng đã được tạo', '2026-08-02 01:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('38238457-897b-4133-aea1-0fc843bb77cf', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'confirmed', 'Đơn hàng đã được duyệt', '2026-08-02 04:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('04f0ce7b-c588-48e6-b0bd-d282b031d1bb', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'processing', 'Đơn hàng đang được đóng gói', '2026-08-02 21:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('0c23748e-e875-4d5a-99a9-9b621b67c1a2', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-08-03 07:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('08d4f718-03b9-4643-b138-3d29a1c6922d', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'delivered', 'Giao hàng thành công', '2026-08-05 07:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('3f0e843b-9f7e-4cfc-a4ff-7340a7898ca5', '75c5a886-fe70-4b56-9325-dc7088ba421b', 'pending', 'Đơn hàng đã được tạo', '2026-08-11 09:45:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('cc8b4d5e-a2a3-4d86-a1ce-fa61b0c90c70', '75c5a886-fe70-4b56-9325-dc7088ba421b', 'confirmed', 'Đơn hàng đã được duyệt', '2026-08-11 12:45:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('7b95231d-fbb0-45be-b5a7-9e7fe0634f1c', '75c5a886-fe70-4b56-9325-dc7088ba421b', 'cancelled', 'Khách không nghe máy khi xác nhận giao hàng', '2026-08-12 10:45:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('afb9ca7c-e196-4a9a-a2d5-2f996de8eb18', '95212493-81ce-42bf-84ea-409400971d73', 'pending', 'Đơn hàng đã được tạo', '2026-08-27 03:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('a5cfb7e0-4f43-45d0-a203-177ee09b2122', '95212493-81ce-42bf-84ea-409400971d73', 'confirmed', 'Thanh toán thành công — đơn hàng được duyệt tự động', '2026-08-27 06:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('511b52b9-fed5-40e7-a4bc-05935c094f72', '95212493-81ce-42bf-84ea-409400971d73', 'processing', 'Đơn hàng đang được đóng gói', '2026-08-27 23:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('a9b3dd1f-b7c6-40a3-93f4-5528e5f90ab6', '95212493-81ce-42bf-84ea-409400971d73', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-08-28 09:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('db898b3c-4ca9-47f6-952e-2ae768a3b0b6', '95212493-81ce-42bf-84ea-409400971d73', 'delivered', 'Giao hàng thành công', '2026-08-30 09:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('6ea87364-4520-4e30-bb4c-b781ab83a861', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'pending', 'Đơn hàng đã được tạo', '2026-09-04 12:25:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('b4364960-9c10-49ea-a9c7-0c6d44a2e0ec', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'confirmed', 'Đơn hàng đã được duyệt', '2026-09-04 15:25:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('2e6faf97-27ba-4e1b-8f72-a56272e71dbc', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'processing', 'Đơn hàng đang được đóng gói', '2026-09-05 08:25:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('ced85321-55ab-40b4-9192-0dc25c4d6a94', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-09-05 18:25:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('5a0f4a83-9571-4278-8e9d-d7293b363bce', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'delivered', 'Giao hàng thành công', '2026-09-07 18:25:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('60c4c9f7-cf80-451c-b75f-7fea5d657a78', '49fe8bb4-6312-459d-af9d-bb5ec72e021d', 'pending', 'Đơn hàng đã được tạo', '2026-09-15 06:10:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('8337f3ac-9d7b-41ac-b6d6-a8ebe074ba7a', '49fe8bb4-6312-459d-af9d-bb5ec72e021d', 'cancelled', 'Thanh toán MoMo không thành công', '2026-09-15 08:10:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('0735251f-0715-42ac-98a6-854e2e1a0d1b', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'pending', 'Đơn hàng đã được tạo', '2026-09-26 02:50:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('10f95a6e-d6a7-4aa0-9c89-0564acc707ec', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'confirmed', 'Đơn hàng đã được duyệt', '2026-09-26 05:50:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('c452d727-2842-4e7e-9d3e-f0a8fbbdf9f0', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'processing', 'Đơn hàng đang được đóng gói', '2026-09-26 22:50:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('b38dfaaa-2933-43b6-8015-9f8f97906cd9', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-09-27 08:50:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('e2cd80d9-168d-4ba7-a55d-dccd3895818b', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'delivered', 'Giao hàng thành công', '2026-09-29 08:50:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('d44e3882-a58e-447b-9a3c-054894f7dc8b', '705f2d06-60d5-4a16-97dc-40cdeedeb5ef', 'pending', 'Đơn hàng đã được tạo', '2026-10-06 14:35:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('64831da6-5a2a-49a8-97ef-e63b6be67351', '705f2d06-60d5-4a16-97dc-40cdeedeb5ef', 'confirmed', 'Thanh toán thành công — đơn hàng được duyệt tự động', '2026-10-06 17:35:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('00789dcb-1c2c-43a9-b673-8c7fd0976894', '705f2d06-60d5-4a16-97dc-40cdeedeb5ef', 'cancelled', 'Hàng bị vỡ khi đóng gói, hoàn tiền cho khách', '2026-10-07 15:35:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('0266d4eb-7dd6-44b9-b015-19e95fe9d5a0', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'pending', 'Đơn hàng đã được tạo', '2026-10-14 08:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('1cd20baf-5e30-4329-af5d-7bce1a296961', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'confirmed', 'Đơn hàng đã được duyệt', '2026-10-14 11:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('7ec46d71-27ee-4f7f-a1d9-c999a7c0d042', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'processing', 'Đơn hàng đang được đóng gói', '2026-10-15 04:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('d208f11b-0e2f-4f4d-9962-b520c5bbab3b', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-10-15 14:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('51db316d-b896-4e45-ba49-126fcd988617', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'delivered', 'Giao hàng thành công', '2026-10-17 14:00:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('e6214444-12cc-42ad-8d56-a130b44316d7', 'bec44351-6499-4f96-981c-a971138c06be', 'pending', 'Đơn hàng đã được tạo', '2026-10-28 05:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('bff77d9f-a72e-499a-a1e5-38412b8fe936', 'bec44351-6499-4f96-981c-a971138c06be', 'confirmed', 'Thanh toán thành công — đơn hàng được duyệt tự động', '2026-10-28 05:21:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('1fd2c0e2-ef64-4990-b07e-707bc53994b6', 'bec44351-6499-4f96-981c-a971138c06be', 'processing', 'Đơn hàng đang được đóng gói', '2026-10-29 01:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('095cafff-93af-43d7-a8a0-a7b5a5a18c75', 'bec44351-6499-4f96-981c-a971138c06be', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-10-29 11:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('f295a65c-fa6a-431c-b2b9-6a168013a412', 'bec44351-6499-4f96-981c-a971138c06be', 'delivered', 'Giao hàng thành công', '2026-10-31 11:15:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('52c22647-0bb5-48cf-b55c-b704b50a7109', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'pending', 'Đơn hàng đã được tạo', '2026-11-07 03:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('3c39af21-5750-4bc5-93b4-32209a117d4d', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'confirmed', 'Đơn hàng đã được duyệt', '2026-11-07 06:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('b362edbb-29d6-4584-99a6-fb03b0165afe', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'processing', 'Đơn hàng đang được đóng gói', '2026-11-07 23:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('2c90a058-e973-497b-a4c4-5aec899688be', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-11-08 09:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('44525b90-0582-48f2-ad54-bfc6a5abaa13', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'delivered', 'Giao hàng thành công', '2026-11-10 09:20:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('e07c7172-dcb3-4615-8b8e-5da0a4c4199e', '070b420d-91e4-408e-af35-20835da1b63d', 'pending', 'Đơn hàng đã được tạo', '2026-11-18 10:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('87a2e165-fe24-4d53-a18c-a035efbd2f75', '070b420d-91e4-408e-af35-20835da1b63d', 'confirmed', 'Thanh toán thành công — đơn hàng được duyệt tự động', '2026-11-18 13:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('dd73dbda-348a-4948-9278-c55936b0f8b4', '070b420d-91e4-408e-af35-20835da1b63d', 'processing', 'Đơn hàng đang được đóng gói', '2026-11-19 06:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('4e318b10-628e-4109-b6aa-e9461941920b', '070b420d-91e4-408e-af35-20835da1b63d', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-11-19 16:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('1f4025ac-673d-4ed2-b550-ae54a9f97731', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'pending', 'Đơn hàng đã được tạo', '2026-11-21 01:55:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('6821ad5f-bda3-4476-82bd-98aa5a358723', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'confirmed', 'Đơn hàng đã được duyệt', '2026-11-21 04:55:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('f98b6d85-e3d7-4b40-a10f-124bc6aa4db7', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'processing', 'Đơn hàng đang được đóng gói', '2026-11-21 21:55:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('56cc1a29-9745-4ba2-bb99-b17c70cc0c50', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'shipped', 'Đã bàn giao cho đơn vị vận chuyển', '2026-11-22 07:55:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('dad91474-29e0-4d21-bb6d-1bba51e06bc2', 'e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'pending', 'Đơn hàng đã được tạo', '2026-11-24 07:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('a1eb4c58-1ed7-450e-a511-55fb78996bf1', 'e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'confirmed', 'Đơn hàng đã được duyệt', '2026-11-24 10:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('3103962a-9ed7-412d-a484-1c3af9a45680', 'e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'processing', 'Đơn hàng đang được đóng gói', '2026-11-25 03:40:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('3dd0742a-9c67-443c-98b0-92c595b9af29', '507e51e0-e5aa-4a4d-bd17-9ee4b2c09901', 'pending', 'Đơn hàng đã được tạo', '2026-11-26 02:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('f0cb1c9b-cbd7-4d35-acf8-4657ea3daab7', '507e51e0-e5aa-4a4d-bd17-9ee4b2c09901', 'confirmed', 'Đơn hàng đã được duyệt', '2026-11-26 05:30:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('67c7a6f2-f182-451c-a726-649ba3c61201', '7280d3fa-4270-4d9d-ac3b-eec60fddb808', 'pending', 'Đơn hàng đã được tạo', '2026-11-28 13:05:00');
INSERT INTO public.order_status_history (id, order_id, status, note, created_at) VALUES ('28d6711b-d491-4c9c-9056-99f52eb38ddc', '86abde1d-10ec-42ed-9e34-3eb6144cb286', 'pending', 'Đơn hàng đã được tạo', '2026-11-29 04:45:00');


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('15f5e8cd-f563-4219-bfc7-a3667d81597b', 'DH625700001', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'delivered', 3580000.00, 0.00, 30000.00, 3610000.00, '{"fullName":"Khách Hàng Một","phone":"0900000011","street":"12 Đường Mẫu","ward":"Phường Dịch Vọng","district":"Quận Cầu Giấy","province":"Hà Nội"}', NULL, NULL, 'cod', 'paid', NULL, true, '2026-06-05 02:15:00', '2026-06-08 08:15:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('92489388-1387-428a-a435-ee0888556276', 'DH790000002', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'delivered', 3100000.00, 0.00, 30000.00, 3130000.00, '{"fullName":"Khách Hàng Hai","phone":"0900000012","street":"34 Đường Thử Nghiệm","ward":"Phường Bến Nghé","district":"Quận 1","province":"TP. Hồ Chí Minh"}', NULL, NULL, 'bank_transfer', 'paid', NULL, true, '2026-06-18 13:40:00', '2026-06-21 19:40:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'DH051500003', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'delivered', 2420000.00, 100000.00, 30000.00, 2350000.00, '{"fullName":"Khách Hàng Ba","phone":"0900000013","street":"56 Đường Minh Hoạ","ward":"Phường Hải Châu 1","district":"Quận Hải Châu","province":"Đà Nẵng"}', NULL, 'SAVE10', 'cod', 'paid', NULL, true, '2026-07-03 04:05:00', '2026-07-06 10:05:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('4f2fd340-3790-4311-a8d5-ae42cf02c690', 'DH840800004', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'cancelled', 700000.00, 0.00, 30000.00, 730000.00, '{"fullName":"Khách Hàng Một","phone":"0900000011","street":"12 Đường Mẫu","ward":"Phường Dịch Vọng","district":"Quận Cầu Giấy","province":"Hà Nội"}', NULL, NULL, 'cod', 'unpaid', 'Khách đổi ý, đặt nhầm dung tích', false, '2026-07-12 07:20:00', '2026-07-12 09:20:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'DH905800005', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'delivered', 5200000.00, 0.00, 30000.00, 5230000.00, '{"fullName":"Khách Hàng Bốn","phone":"0900000014","street":"78 Đường Ví Dụ","ward":"Phường Tân An","district":"Quận Ninh Kiều","province":"Cần Thơ"}', NULL, NULL, 'vnpay', 'paid', NULL, true, '2026-07-24 15:10:00', '2026-07-27 21:10:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'DH634200006', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'delivered', 3260000.00, 0.00, 30000.00, 3290000.00, '{"fullName":"Khách Hàng Hai","phone":"0900000012","street":"34 Đường Thử Nghiệm","ward":"Phường Bến Nghé","district":"Quận 1","province":"TP. Hồ Chí Minh"}', NULL, NULL, 'cod', 'paid', NULL, true, '2026-08-02 01:30:00', '2026-08-05 07:30:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('75c5a886-fe70-4b56-9325-dc7088ba421b', 'DH441500007', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'cancelled', 5800000.00, 0.00, 30000.00, 5830000.00, '{"fullName":"Khách Hàng Ba","phone":"0900000013","street":"56 Đường Minh Hoạ","ward":"Phường Hải Châu 1","district":"Quận Hải Châu","province":"Đà Nẵng"}', NULL, NULL, 'cod', 'unpaid', 'Khách không nghe máy khi xác nhận giao hàng', false, '2026-08-11 09:45:00', '2026-08-12 10:45:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('95212493-81ce-42bf-84ea-409400971d73', 'DH799600008', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'delivered', 1380000.00, 0.00, 30000.00, 1410000.00, '{"fullName":"Khách Hàng Bốn","phone":"0900000014","street":"78 Đường Ví Dụ","ward":"Phường Tân An","district":"Quận Ninh Kiều","province":"Cần Thơ"}', NULL, NULL, 'bank_transfer', 'paid', NULL, true, '2026-08-27 03:00:00', '2026-08-30 09:00:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('33698c3c-ee34-4226-b997-8c709a3f7d72', 'DH524700009', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'delivered', 2350000.00, 50000.00, 30000.00, 2330000.00, '{"fullName":"Khách Hàng Một","phone":"0900000011","street":"12 Đường Mẫu","ward":"Phường Dịch Vọng","district":"Quận Cầu Giấy","province":"Hà Nội"}', NULL, 'GIAM50K', 'cod', 'paid', NULL, true, '2026-09-04 12:25:00', '2026-09-07 18:25:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('49fe8bb4-6312-459d-af9d-bb5ec72e021d', 'DH452600010', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'cancelled', 2250000.00, 0.00, 30000.00, 2280000.00, '{"fullName":"Khách Hàng Hai","phone":"0900000012","street":"34 Đường Thử Nghiệm","ward":"Phường Bến Nghé","district":"Quận 1","province":"TP. Hồ Chí Minh"}', NULL, NULL, 'momo', 'failed', 'Thanh toán MoMo không thành công', false, '2026-09-15 06:10:00', '2026-09-15 08:10:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'DH391000011', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'delivered', 3720000.00, 0.00, 30000.00, 3750000.00, '{"fullName":"Khách Hàng Ba","phone":"0900000013","street":"56 Đường Minh Hoạ","ward":"Phường Hải Châu 1","district":"Quận Hải Châu","province":"Đà Nẵng"}', NULL, NULL, 'cod', 'paid', NULL, true, '2026-09-26 02:50:00', '2026-09-29 08:50:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('705f2d06-60d5-4a16-97dc-40cdeedeb5ef', 'DH297300012', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'cancelled', 7500000.00, 0.00, 30000.00, 7530000.00, '{"fullName":"Khách Hàng Bốn","phone":"0900000014","street":"78 Đường Ví Dụ","ward":"Phường Tân An","district":"Quận Ninh Kiều","province":"Cần Thơ"}', NULL, NULL, 'bank_transfer', 'refunded', 'Hàng bị vỡ khi đóng gói, hoàn tiền cho khách', false, '2026-10-06 14:35:00', '2026-10-07 19:35:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('38e6dcee-6513-4d0b-a821-9c47513eecd2', 'DH964800013', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'delivered', 1320000.00, 0.00, 30000.00, 1350000.00, '{"fullName":"Khách Hàng Một","phone":"0900000011","street":"12 Đường Mẫu","ward":"Phường Dịch Vọng","district":"Quận Cầu Giấy","province":"Hà Nội"}', NULL, NULL, 'cod', 'paid', NULL, true, '2026-10-14 08:00:00', '2026-10-17 14:00:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('bec44351-6499-4f96-981c-a971138c06be', 'DH164500014', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'delivered', 900000.00, 90000.00, 30000.00, 840000.00, '{"fullName":"Khách Hàng Hai","phone":"0900000012","street":"34 Đường Thử Nghiệm","ward":"Phường Bến Nghé","district":"Quận 1","province":"TP. Hồ Chí Minh"}', NULL, 'SAVE10', 'vnpay', 'paid', NULL, true, '2026-10-28 05:15:00', '2026-10-31 11:15:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('0103af0a-adfd-412d-ae9f-2c371a1ad235', 'DH021600015', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'delivered', 3400000.00, 0.00, 30000.00, 3430000.00, '{"fullName":"Khách Hàng Ba","phone":"0900000013","street":"56 Đường Minh Hoạ","ward":"Phường Hải Châu 1","district":"Quận Hải Châu","province":"Đà Nẵng"}', NULL, NULL, 'cod', 'paid', NULL, true, '2026-11-07 03:20:00', '2026-11-10 09:20:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('070b420d-91e4-408e-af35-20835da1b63d', 'DH996300016', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'shipped', 3400000.00, 0.00, 30000.00, 3430000.00, '{"fullName":"Khách Hàng Bốn","phone":"0900000014","street":"78 Đường Ví Dụ","ward":"Phường Tân An","district":"Quận Ninh Kiều","province":"Cần Thơ"}', NULL, NULL, 'bank_transfer', 'paid', NULL, true, '2026-11-18 10:05:00', '2026-11-19 16:05:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'DH226100017', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'shipped', 4900000.00, 0.00, 30000.00, 4930000.00, '{"fullName":"Khách Hàng Một","phone":"0900000011","street":"12 Đường Mẫu","ward":"Phường Dịch Vọng","district":"Quận Cầu Giấy","province":"Hà Nội"}', NULL, NULL, 'cod', 'unpaid', NULL, true, '2026-11-21 01:55:00', '2026-11-22 07:55:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'DH506000018', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'processing', 2750000.00, 0.00, 30000.00, 2780000.00, '{"fullName":"Khách Hàng Hai","phone":"0900000012","street":"34 Đường Thử Nghiệm","ward":"Phường Bến Nghé","district":"Quận 1","province":"TP. Hồ Chí Minh"}', NULL, NULL, 'cod', 'unpaid', NULL, true, '2026-11-24 07:40:00', '2026-11-25 03:40:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('507e51e0-e5aa-4a4d-bd17-9ee4b2c09901', 'DH660200019', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'confirmed', 2250000.00, 0.00, 30000.00, 2280000.00, '{"fullName":"Khách Hàng Ba","phone":"0900000013","street":"56 Đường Minh Hoạ","ward":"Phường Hải Châu 1","district":"Quận Hải Châu","province":"Đà Nẵng"}', 'Giao giờ hành chính', NULL, 'cod', 'unpaid', NULL, true, '2026-11-26 02:30:00', '2026-11-26 05:30:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('7280d3fa-4270-4d9d-ac3b-eec60fddb808', 'DH871100020', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'pending', 3780000.00, 0.00, 30000.00, 3810000.00, '{"fullName":"Khách Hàng Bốn","phone":"0900000014","street":"78 Đường Ví Dụ","ward":"Phường Tân An","district":"Quận Ninh Kiều","province":"Cần Thơ"}', 'Gọi trước khi giao', NULL, 'cod', 'unpaid', NULL, false, '2026-11-28 13:05:00', '2026-11-28 13:05:00');
INSERT INTO public.orders (id, order_number, user_id, status, subtotal, discount, shipping_fee, total, shipping_address, note, voucher_code, payment_method, payment_status, cancel_reason, stock_deducted, created_at, updated_at) VALUES ('86abde1d-10ec-42ed-9e34-3eb6144cb286', 'DH927500021', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'pending', 5600000.00, 0.00, 30000.00, 5630000.00, '{"fullName":"Khách Hàng Một","phone":"0900000011","street":"12 Đường Mẫu","ward":"Phường Dịch Vọng","district":"Quận Cầu Giấy","province":"Hà Nội"}', NULL, NULL, 'bank_transfer', 'pending', NULL, false, '2026-11-29 04:45:00', '2026-11-29 04:45:00');


--
-- Data for Name: payment_history; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('e8ba690e-f0c2-4cb2-a084-2ff9261ad27e', '5bd9a82e-647b-457a-8c1a-ad69c862f031', 'PENDING', 'Payment initialized: Cash on delivery', '2026-06-05 02:15:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('55859f16-7bbf-4bb7-af97-cb6def7cdc1f', 'bf2c57c8-b0aa-4bae-80d4-0b2e623a74d4', 'PENDING', 'Payment initialized: Bank transfer', '2026-06-18 13:40:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('54c95f0b-22f1-4d15-9c96-9e6c21857c49', 'bf2c57c8-b0aa-4bae-80d4-0b2e623a74d4', 'PENDING', 'Awaiting customer bank transfer', '2026-06-18 13:40:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('6e946348-dd03-4925-8137-f02176ae63e7', 'bf2c57c8-b0aa-4bae-80d4-0b2e623a74d4', 'PAID', 'Admin confirmed bank transfer received', '2026-06-18 16:40:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('d0abb97e-c666-4ee4-b1c6-8f7d4958ba87', 'd754d964-da52-4852-bbff-e851414aebc2', 'PENDING', 'Payment initialized: Cash on delivery', '2026-07-03 04:05:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('d888a5f2-03cb-46af-bd35-b8dadfce22aa', 'a7551f19-77a0-45de-9af8-de0a5b1337ac', 'PENDING', 'Payment initialized: Cash on delivery', '2026-07-12 07:20:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('f824ff2c-af34-484a-b3c3-86788062ebe0', '087f29db-5a5d-4682-a687-02f9be79e827', 'PROCESSING', 'Payment initialized: VNPay', '2026-07-24 15:10:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('55a82e3b-362a-4da3-8aeb-1d5c954ed0bb', '087f29db-5a5d-4682-a687-02f9be79e827', 'PAID', 'VNPay payment successful', '2026-07-24 15:16:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('0470aa89-ea42-4d50-a157-858a89c97936', 'fb189101-db62-42a5-8ece-8b6db8a94c14', 'PENDING', 'Payment initialized: Cash on delivery', '2026-08-02 01:30:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('e48471be-4e2d-4ae1-9fda-bba9fdf19015', 'f7856829-8c85-4adc-a05e-dc90aada2528', 'PENDING', 'Payment initialized: Cash on delivery', '2026-08-11 09:45:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('36c6aa59-8113-408c-9f20-8f39984cc04c', '3008dc63-ed28-4780-9710-c3653c3bfb89', 'PENDING', 'Payment initialized: Bank transfer', '2026-08-27 03:00:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('b544e7b8-55e9-4c13-9985-e3fca34093c6', '3008dc63-ed28-4780-9710-c3653c3bfb89', 'PENDING', 'Awaiting customer bank transfer', '2026-08-27 03:00:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('507f4c6c-c6b8-469f-9590-0646e2a81f14', '3008dc63-ed28-4780-9710-c3653c3bfb89', 'PAID', 'Admin confirmed bank transfer received', '2026-08-27 06:00:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('faa16c1a-2f20-4b00-92cf-8f8478abc017', '8dec963d-268d-48de-94b8-54d975218f86', 'PENDING', 'Payment initialized: Cash on delivery', '2026-09-04 12:25:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('76f185ec-c038-46b9-81d9-ce6ec738ac1c', '438df1f4-e546-43ac-af18-5ad9bf09c4ef', 'PROCESSING', 'Payment initialized: MoMo', '2026-09-15 06:10:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('c03ef36d-3859-4679-b6b3-14ca5678e510', '438df1f4-e546-43ac-af18-5ad9bf09c4ef', 'FAILED', 'MoMo failed: giao dịch bị từ chối (dữ liệu demo)', '2026-09-15 06:22:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('e6524222-d37d-4417-ae36-a48a61a03733', 'b4f17223-c357-49af-9d0a-5d462aaa33f4', 'PENDING', 'Payment initialized: Cash on delivery', '2026-09-26 02:50:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('f85fe477-4c4a-48ad-9102-4ed512a38cba', '13e64617-a00f-4811-b79f-91bd16acc087', 'PENDING', 'Payment initialized: Bank transfer', '2026-10-06 14:35:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('80f21ab4-a8ad-4186-a3f5-487b2e6a754d', '13e64617-a00f-4811-b79f-91bd16acc087', 'PENDING', 'Awaiting customer bank transfer', '2026-10-06 14:35:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('1062139a-8e06-4cea-b599-9b413d5a0608', '13e64617-a00f-4811-b79f-91bd16acc087', 'PAID', 'Admin confirmed bank transfer received', '2026-10-06 17:35:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('23c58d52-b264-400a-b022-72a18751c7db', '13e64617-a00f-4811-b79f-91bd16acc087', 'REFUNDED', 'Hoàn tiền cho đơn đã huỷ', '2026-10-07 19:35:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('d9dd6218-88a8-4962-a6f1-2b9d4ae1b014', '9042f434-c580-4bce-b715-9ba6f9fcb70c', 'PENDING', 'Payment initialized: Cash on delivery', '2026-10-14 08:00:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('c0b65bc8-cc96-4899-8079-dc5c43bf2e1b', '61e1dbfe-1237-4c14-aa9e-d5eb54e6846f', 'PROCESSING', 'Payment initialized: VNPay', '2026-10-28 05:15:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('de1c768e-1d24-4efd-82f5-fc6849b8d63d', '61e1dbfe-1237-4c14-aa9e-d5eb54e6846f', 'PAID', 'VNPay payment successful', '2026-10-28 05:21:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('d221bdb3-d4ef-419c-b3dd-ed25ca05882f', '7083f66b-df9a-481b-834f-88647ce7408c', 'PENDING', 'Payment initialized: Cash on delivery', '2026-11-07 03:20:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('50860fa4-6fd7-4d75-acdb-8c56400185e7', 'b3485f00-81d2-448f-aeaa-ebce1dad9f98', 'PENDING', 'Payment initialized: Bank transfer', '2026-11-18 10:05:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('7a47ccbb-880e-456f-a0c4-5c4e3d9110d8', 'b3485f00-81d2-448f-aeaa-ebce1dad9f98', 'PENDING', 'Awaiting customer bank transfer', '2026-11-18 10:05:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('e507bbaa-b2c7-4e88-85d8-4bc365fff7ef', 'b3485f00-81d2-448f-aeaa-ebce1dad9f98', 'PAID', 'Admin confirmed bank transfer received', '2026-11-18 13:05:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('7c2ddf1d-8fa3-4d17-aebf-dc6d3a7e1757', '5e4cb973-b02e-4321-85b4-22cccc499803', 'PENDING', 'Payment initialized: Cash on delivery', '2026-11-21 01:55:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('bd2d8598-ba1a-44eb-a38e-d374e40e1a5d', 'a3299bf5-7af1-4973-9ca8-f78bd04283d0', 'PENDING', 'Payment initialized: Cash on delivery', '2026-11-24 07:40:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('bb35049c-3041-4ae0-89b7-16c14e7c8aa3', 'fddbc295-482a-46f3-be98-1a644278f698', 'PENDING', 'Payment initialized: Cash on delivery', '2026-11-26 02:30:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('d516eb07-17de-4416-ad97-f8d39bf8c3ba', '4ea844b3-e1ac-4c11-8b71-cc943a90859c', 'PENDING', 'Payment initialized: Cash on delivery', '2026-11-28 13:05:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('40b5f54b-afdb-490a-9a33-16b2087667c4', 'c0f4db84-d4ad-4c3c-abba-80ce765c74b9', 'PENDING', 'Payment initialized: Bank transfer', '2026-11-29 04:45:00');
INSERT INTO public.payment_history (id, payment_id, status, message, created_at) VALUES ('d76d041c-90ec-431f-9aa9-70715400b601', 'c0f4db84-d4ad-4c3c-abba-80ce765c74b9', 'PENDING', 'Awaiting customer bank transfer', '2026-11-29 04:45:00');


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('5bd9a82e-647b-457a-8c1a-ad69c862f031', '15f5e8cd-f563-4219-bfc7-a3667d81597b', 'COD', 'PENDING', 3610000.00, 'DH625700001', NULL, NULL, 'pay-15f5e8cd-f563-4219-bfc7-a3667d81597b-COD', NULL, '2026-06-05 02:15:00', '2026-06-05 02:15:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('bf2c57c8-b0aa-4bae-80d4-0b2e623a74d4', '92489388-1387-428a-a435-ee0888556276', 'BANK_TRANSFER', 'PAID', 3130000.00, 'DH790000002', 'DEMO-DH790000002', NULL, 'pay-92489388-1387-428a-a435-ee0888556276-BANK_TRANSFER', '2026-06-18 16:40:00', '2026-06-18 13:40:00', '2026-06-18 16:40:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('d754d964-da52-4852-bbff-e851414aebc2', 'dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865', 'COD', 'PENDING', 2350000.00, 'DH051500003', NULL, NULL, 'pay-dc3ccb9e-2d6e-411e-b7e4-8ef9352f3865-COD', NULL, '2026-07-03 04:05:00', '2026-07-03 04:05:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('a7551f19-77a0-45de-9af8-de0a5b1337ac', '4f2fd340-3790-4311-a8d5-ae42cf02c690', 'COD', 'PENDING', 730000.00, 'DH840800004', NULL, NULL, 'pay-4f2fd340-3790-4311-a8d5-ae42cf02c690-COD', NULL, '2026-07-12 07:20:00', '2026-07-12 07:20:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('087f29db-5a5d-4682-a687-02f9be79e827', '8ed0ff15-52b4-49c5-814c-a9c8a1d4de45', 'VNPAY', 'PAID', 5230000.00, 'DH905800005', 'DEMO-DH905800005', '{"demo":true}', 'pay-8ed0ff15-52b4-49c5-814c-a9c8a1d4de45-VNPAY', '2026-07-24 15:16:00', '2026-07-24 15:10:00', '2026-07-24 15:16:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('fb189101-db62-42a5-8ece-8b6db8a94c14', 'a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b', 'COD', 'PENDING', 3290000.00, 'DH634200006', NULL, NULL, 'pay-a35b883a-f29a-4ae7-be98-3b5a6ff5cc7b-COD', NULL, '2026-08-02 01:30:00', '2026-08-02 01:30:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('f7856829-8c85-4adc-a05e-dc90aada2528', '75c5a886-fe70-4b56-9325-dc7088ba421b', 'COD', 'PENDING', 5830000.00, 'DH441500007', NULL, NULL, 'pay-75c5a886-fe70-4b56-9325-dc7088ba421b-COD', NULL, '2026-08-11 09:45:00', '2026-08-11 09:45:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('3008dc63-ed28-4780-9710-c3653c3bfb89', '95212493-81ce-42bf-84ea-409400971d73', 'BANK_TRANSFER', 'PAID', 1410000.00, 'DH799600008', 'DEMO-DH799600008', NULL, 'pay-95212493-81ce-42bf-84ea-409400971d73-BANK_TRANSFER', '2026-08-27 06:00:00', '2026-08-27 03:00:00', '2026-08-27 06:00:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('8dec963d-268d-48de-94b8-54d975218f86', '33698c3c-ee34-4226-b997-8c709a3f7d72', 'COD', 'PENDING', 2330000.00, 'DH524700009', NULL, NULL, 'pay-33698c3c-ee34-4226-b997-8c709a3f7d72-COD', NULL, '2026-09-04 12:25:00', '2026-09-04 12:25:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('438df1f4-e546-43ac-af18-5ad9bf09c4ef', '49fe8bb4-6312-459d-af9d-bb5ec72e021d', 'MOMO', 'FAILED', 2280000.00, 'DH452600010', NULL, NULL, 'pay-49fe8bb4-6312-459d-af9d-bb5ec72e021d-MOMO', NULL, '2026-09-15 06:10:00', '2026-09-15 06:22:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('b4f17223-c357-49af-9d0a-5d462aaa33f4', 'f33e44c4-fb05-42ec-a5dc-1353398a61e4', 'COD', 'PENDING', 3750000.00, 'DH391000011', NULL, NULL, 'pay-f33e44c4-fb05-42ec-a5dc-1353398a61e4-COD', NULL, '2026-09-26 02:50:00', '2026-09-26 02:50:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('13e64617-a00f-4811-b79f-91bd16acc087', '705f2d06-60d5-4a16-97dc-40cdeedeb5ef', 'BANK_TRANSFER', 'REFUNDED', 7530000.00, 'DH297300012', 'DEMO-DH297300012', NULL, 'pay-705f2d06-60d5-4a16-97dc-40cdeedeb5ef-BANK_TRANSFER', '2026-10-06 17:35:00', '2026-10-06 14:35:00', '2026-10-07 19:35:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('9042f434-c580-4bce-b715-9ba6f9fcb70c', '38e6dcee-6513-4d0b-a821-9c47513eecd2', 'COD', 'PENDING', 1350000.00, 'DH964800013', NULL, NULL, 'pay-38e6dcee-6513-4d0b-a821-9c47513eecd2-COD', NULL, '2026-10-14 08:00:00', '2026-10-14 08:00:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('61e1dbfe-1237-4c14-aa9e-d5eb54e6846f', 'bec44351-6499-4f96-981c-a971138c06be', 'VNPAY', 'PAID', 840000.00, 'DH164500014', 'DEMO-DH164500014', '{"demo":true}', 'pay-bec44351-6499-4f96-981c-a971138c06be-VNPAY', '2026-10-28 05:21:00', '2026-10-28 05:15:00', '2026-10-28 05:21:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('7083f66b-df9a-481b-834f-88647ce7408c', '0103af0a-adfd-412d-ae9f-2c371a1ad235', 'COD', 'PENDING', 3430000.00, 'DH021600015', NULL, NULL, 'pay-0103af0a-adfd-412d-ae9f-2c371a1ad235-COD', NULL, '2026-11-07 03:20:00', '2026-11-07 03:20:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('b3485f00-81d2-448f-aeaa-ebce1dad9f98', '070b420d-91e4-408e-af35-20835da1b63d', 'BANK_TRANSFER', 'PAID', 3430000.00, 'DH996300016', 'DEMO-DH996300016', NULL, 'pay-070b420d-91e4-408e-af35-20835da1b63d-BANK_TRANSFER', '2026-11-18 13:05:00', '2026-11-18 10:05:00', '2026-11-18 13:05:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('5e4cb973-b02e-4321-85b4-22cccc499803', 'bf7322b5-fa26-4cfa-8f74-69e8d7429277', 'COD', 'PENDING', 4930000.00, 'DH226100017', NULL, NULL, 'pay-bf7322b5-fa26-4cfa-8f74-69e8d7429277-COD', NULL, '2026-11-21 01:55:00', '2026-11-21 01:55:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('a3299bf5-7af1-4973-9ca8-f78bd04283d0', 'e4195341-b77e-49e4-9750-1ee4ca4c9fc8', 'COD', 'PENDING', 2780000.00, 'DH506000018', NULL, NULL, 'pay-e4195341-b77e-49e4-9750-1ee4ca4c9fc8-COD', NULL, '2026-11-24 07:40:00', '2026-11-24 07:40:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('fddbc295-482a-46f3-be98-1a644278f698', '507e51e0-e5aa-4a4d-bd17-9ee4b2c09901', 'COD', 'PENDING', 2280000.00, 'DH660200019', NULL, NULL, 'pay-507e51e0-e5aa-4a4d-bd17-9ee4b2c09901-COD', NULL, '2026-11-26 02:30:00', '2026-11-26 02:30:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('4ea844b3-e1ac-4c11-8b71-cc943a90859c', '7280d3fa-4270-4d9d-ac3b-eec60fddb808', 'COD', 'PENDING', 3810000.00, 'DH871100020', NULL, NULL, 'pay-7280d3fa-4270-4d9d-ac3b-eec60fddb808-COD', NULL, '2026-11-28 13:05:00', '2026-11-28 13:05:00');
INSERT INTO public.payments (id, order_id, payment_method, payment_status, amount, transaction_id, gateway_transaction_id, gateway_response, idempotency_key, paid_at, created_at, updated_at) VALUES ('c0f4db84-d4ad-4c3c-abba-80ce765c74b9', '86abde1d-10ec-42ed-9e34-3eb6144cb286', 'BANK_TRANSFER', 'PENDING', 5630000.00, 'DH927500021', NULL, NULL, 'pay-86abde1d-10ec-42ed-9e34-3eb6144cb286-BANK_TRANSFER', NULL, '2026-11-29 04:45:00', '2026-11-29 04:45:00');


--
-- Data for Name: product_images; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('ee886143-4492-4f1a-8c35-f401f9e7dea3', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', NULL, 'https://placehold.co/600x800?text=Khadlaj%20Snow', 0, '2026-05-20 02:00:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('80987833-5ca6-43cf-8829-902e5afa66ad', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', 'f1285350-67c4-45e9-884d-dc18c27e7504', 'https://placehold.co/600x800?text=Khadlaj%20Snow', 0, '2026-05-20 02:00:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('db81d03c-8a76-40c9-a4db-5e31aa67ecfe', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', '49aaa45d-1477-4686-8635-e9a19a7d4fe6', 'https://placehold.co/600x800?text=Khadlaj%20Snow', 0, '2026-05-20 02:00:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('f53bb30c-77d3-414e-992b-f0d27f4f4180', '87ed6d42-bb70-4019-8fe7-7a3a98c98635', NULL, 'https://placehold.co/600x800?text=FA%20Spicy%20Amber', 0, '2026-05-20 02:01:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('d4a73fc4-a293-4b26-9487-caaac4e49fcd', '87ed6d42-bb70-4019-8fe7-7a3a98c98635', '070bfb26-3db6-458f-8c98-7c5d3fb220a4', 'https://placehold.co/600x800?text=FA%20Spicy%20Amber', 0, '2026-05-20 02:01:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('72bf0b56-028d-4539-a2ec-bed37531bda6', '87ed6d42-bb70-4019-8fe7-7a3a98c98635', 'bd2680e7-1c82-44a4-a05f-c21dd806d144', 'https://placehold.co/600x800?text=FA%20Spicy%20Amber', 0, '2026-05-20 02:01:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('6f330b8a-c67b-475e-81d3-c91f94196ff4', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', NULL, 'https://placehold.co/600x800?text=YSL%20Y', 0, '2026-05-20 02:02:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b9ce1506-6f88-400a-b9ff-740f981448b8', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', 'c0d3c5fe-2007-49af-8573-d88c9a86d842', 'https://placehold.co/600x800?text=YSL%20Y', 0, '2026-05-20 02:02:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('3d22b5e5-62de-4eeb-a9c8-80ef1ab8033f', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', '420c3b4d-65b1-4309-88f3-09e597a97cc2', 'https://placehold.co/600x800?text=YSL%20Y', 0, '2026-05-20 02:02:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('1f1cc0b8-0ced-4e38-af11-f2480e68f97d', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', NULL, 'https://placehold.co/600x800?text=Armaf%20Suits', 0, '2026-05-20 02:03:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('2965fd68-c047-4b59-90c8-9cec279b1481', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', 'ae400ed7-63da-433c-afba-ac9f84a756b6', 'https://placehold.co/600x800?text=Armaf%20Suits', 0, '2026-05-20 02:03:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('56a45435-3a01-44b5-915f-3a1edc3edd38', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', '642e36a9-792d-46d4-8b37-4027d1186d95', 'https://placehold.co/600x800?text=Armaf%20Suits', 0, '2026-05-20 02:03:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('7e510863-4044-42f9-abc2-65e9f8cd9283', 'd5e52991-6320-4846-b2a0-acf4c6b8a656', NULL, 'https://placehold.co/600x800?text=Armaf%20Ody%20Aqua', 0, '2026-05-20 02:04:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5493e159-c16a-49d2-a08d-25f5c1c6de7c', 'd5e52991-6320-4846-b2a0-acf4c6b8a656', '4052ede9-95d2-41ce-abc8-035f253b558c', 'https://placehold.co/600x800?text=Armaf%20Ody%20Aqua', 0, '2026-05-20 02:04:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('2bf399ef-85c8-43f4-a56d-5d70183d7330', 'd5e52991-6320-4846-b2a0-acf4c6b8a656', 'bac3302a-f4a2-4ca3-bb16-d822dadeee03', 'https://placehold.co/600x800?text=Armaf%20Ody%20Aqua', 0, '2026-05-20 02:04:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('03985ec6-8cf7-4010-b9eb-3c06b0c58a4e', '26c1fbeb-b253-4edc-8a72-98958de5dd8c', NULL, 'https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue', 0, '2026-05-20 02:05:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('e03ea973-512f-4ab3-b7d4-29fb5c1c3fd9', '26c1fbeb-b253-4edc-8a72-98958de5dd8c', 'ba688922-1055-4eee-bec0-63c0db91b0eb', 'https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue', 0, '2026-05-20 02:05:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a701ba2d-9de8-423b-89b9-e424435a74e3', '26c1fbeb-b253-4edc-8a72-98958de5dd8c', 'e864ec66-bc7d-4ba5-a20b-67461cd4b5e9', 'https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue', 0, '2026-05-20 02:05:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('18effc31-ef18-447d-bdbb-5507d3408217', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', NULL, 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', 0, '2026-05-20 02:06:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('141db4af-1187-49f0-bda2-cf7ec5dc51ca', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', '3d8c855a-75b5-495e-b3fc-990169a40928', 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', 0, '2026-05-20 02:06:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c79f3c7d-f079-4465-bf9e-a8da034f7417', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', '718d42f3-2d7d-412d-a3c3-80dca0fd26b7', 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', 0, '2026-05-20 02:06:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('cb719b3b-2505-44f0-a5d1-0615b8841dd3', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', NULL, 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', 0, '2026-05-20 02:07:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('d7702f37-6e77-44a1-9e35-5b0316143d14', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'a0158f25-74dc-4dd2-b03e-2cfda9e7d527', 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', 0, '2026-05-20 02:07:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('57dcdbf5-e088-4220-97ed-82f537c7c643', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'e8a84fed-58c8-4bac-9b7d-53f16ba302df', 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', 0, '2026-05-20 02:07:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b741d998-9cd6-4fb6-a688-93a3da3ffcc6', '0d012afb-33d6-4314-8e5e-d9a777aba5da', NULL, 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 0, '2026-05-20 02:08:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('55d297ea-2524-4db4-8558-f1a80c8489c6', '0d012afb-33d6-4314-8e5e-d9a777aba5da', '48161625-7520-414e-88f5-76904fd43bf1', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 0, '2026-05-20 02:08:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5e7dd755-9f8e-455e-9f22-86d31195055e', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'e7502d99-03fb-4a74-bc71-5318bd55badf', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', 0, '2026-05-20 02:08:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('130fcf63-75f4-4168-941f-b5181dd21e3a', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', NULL, 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', 0, '2026-05-20 02:09:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('96786cc6-59b3-4a54-b65d-8516dbe86bc5', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', '1a9edbee-a89c-4463-a93d-32512968073a', 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', 0, '2026-05-20 02:09:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a5780739-daa9-46be-a4db-b2b9451a23f6', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', '73798df9-fc8d-4b86-a082-2c3c56588d07', 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', 0, '2026-05-20 02:09:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('f8ed317a-59e2-473b-95ae-33eb6b480b3d', '74a02642-56b7-43db-ad7d-1ed7e372b415', NULL, 'https://placehold.co/600x800?text=Giorgio%20Armani%20Code', 0, '2026-05-20 02:10:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('7dfad645-aeec-4864-83e2-4471eb75037b', '74a02642-56b7-43db-ad7d-1ed7e372b415', '750a1a95-08fe-41bf-934d-514efeafbf8b', 'https://placehold.co/600x800?text=Giorgio%20Armani%20Code', 0, '2026-05-20 02:10:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('7cfd4cbb-ae90-4a0f-a52f-a7ba81dafcc2', '74a02642-56b7-43db-ad7d-1ed7e372b415', '52cd5c61-76da-4f44-af94-ca763340c98b', 'https://placehold.co/600x800?text=Giorgio%20Armani%20Code', 0, '2026-05-20 02:10:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c62c6c66-dad9-413c-b89b-83609bd244e0', '5b321fec-cee1-46ed-be92-c3988f76c3d4', NULL, 'https://placehold.co/600x800?text=Dior%20Homme%20Intense', 0, '2026-05-20 02:11:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('08a0d13f-7726-4e0e-9097-22d0acd1bcef', '5b321fec-cee1-46ed-be92-c3988f76c3d4', '7b3b50de-32c9-4456-b206-39328acecf56', 'https://placehold.co/600x800?text=Dior%20Homme%20Intense', 0, '2026-05-20 02:11:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b6d46742-8822-43e2-a47d-59a440e2ce3f', '5b321fec-cee1-46ed-be92-c3988f76c3d4', '4a45bdee-9e27-495f-a58e-56db4aa15c79', 'https://placehold.co/600x800?text=Dior%20Homme%20Intense', 0, '2026-05-20 02:11:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c537077c-47f9-490f-8eb4-2e41b3e8a433', '7a579a1a-1158-457a-ae0b-c0cfb1f5687a', NULL, 'https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme', 0, '2026-05-20 02:12:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('ae9337b9-5828-4b5b-af6a-0d92860eda97', '7a579a1a-1158-457a-ae0b-c0cfb1f5687a', 'a07f9932-7305-485d-8d43-82b1b198275b', 'https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme', 0, '2026-05-20 02:12:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('fdba4033-6a2e-447c-ab01-bcda4131a6bc', '7a579a1a-1158-457a-ae0b-c0cfb1f5687a', '136496f9-2e83-4aeb-8f8b-327d4426d7fa', 'https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme', 0, '2026-05-20 02:12:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('252c83d8-8d41-41e4-9dc5-295b1629b984', 'e9626f5a-cc99-46d1-a134-6d3378b87143', NULL, 'https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon', 0, '2026-05-20 02:13:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('67895793-7464-451d-b077-bf0c08e1e41d', 'e9626f5a-cc99-46d1-a134-6d3378b87143', '2606219b-9976-48b9-b49e-29b92c667f24', 'https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon', 0, '2026-05-20 02:13:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('d7e9ee15-e525-4bca-9eba-56c67a46e820', 'e9626f5a-cc99-46d1-a134-6d3378b87143', 'ea7ca8bc-4283-4aac-8bac-ab4aaf06f279', 'https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon', 0, '2026-05-20 02:13:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('badcd9bd-9dd3-4a32-9b24-7f7b00d2dc21', '9a32db47-c8b2-4772-8368-fded5dffd577', NULL, 'https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2', 0, '2026-05-20 02:14:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('ea4a072e-d908-4670-b90c-2c1d79ee431b', '9a32db47-c8b2-4772-8368-fded5dffd577', 'ce5a2335-54ef-4536-9177-888325e6f9b7', 'https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2', 0, '2026-05-20 02:14:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('bc76dd61-e2d6-48fd-9ac0-007582ec760d', '9a32db47-c8b2-4772-8368-fded5dffd577', '45022b18-9eff-4ce9-80dc-62f79a83559b', 'https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2', 0, '2026-05-20 02:14:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('675abb3f-55bd-40a2-bb91-c863fd69c47d', 'cc95980d-b04e-4514-95c8-54d4415f9d48', NULL, 'https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme', 0, '2026-05-20 02:15:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('1fc99375-9747-46e1-86ae-8f71b56e0db2', 'cc95980d-b04e-4514-95c8-54d4415f9d48', 'b3d26471-6192-4cbb-b4e8-078b40813a6e', 'https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme', 0, '2026-05-20 02:15:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('2ce6c6e6-7bd9-4443-b5b9-959378ceea8e', 'cc95980d-b04e-4514-95c8-54d4415f9d48', '4a6a4366-182a-4de4-acf1-3dee5891a3ee', 'https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme', 0, '2026-05-20 02:15:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c88164b4-a3b9-4a20-937f-e671d2b8a0dc', '39fdb9b8-338f-47be-b0cd-2a04f8bfac00', NULL, 'https://placehold.co/600x800?text=Burberry%20Hero', 0, '2026-05-20 02:16:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('7f8bf3d3-c4b4-4c2b-94bc-e771e02fac14', '39fdb9b8-338f-47be-b0cd-2a04f8bfac00', '3a105e14-cf3f-4500-9e90-f2ed987ec8c1', 'https://placehold.co/600x800?text=Burberry%20Hero', 0, '2026-05-20 02:16:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b9e079d3-02cb-40df-95b1-8bc4c5cf1ed2', '39fdb9b8-338f-47be-b0cd-2a04f8bfac00', '60122ec7-cc81-48d5-a901-69955b074b53', 'https://placehold.co/600x800?text=Burberry%20Hero', 0, '2026-05-20 02:16:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('18e52a2d-79be-4aec-aaaf-001daa44ef4f', 'c95a8250-9566-467d-8660-b686b6421d97', NULL, 'https://placehold.co/600x800?text=Hugo%20Boss%20Bottled', 0, '2026-05-20 02:17:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a4a24e14-2477-4c25-b3ca-0cc4f9a94cd7', 'c95a8250-9566-467d-8660-b686b6421d97', '6edb212e-3124-44b9-9a54-13a07ef2db9a', 'https://placehold.co/600x800?text=Hugo%20Boss%20Bottled', 0, '2026-05-20 02:17:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('73fdfbc5-6d44-4070-ae57-f4b71a096f54', 'c95a8250-9566-467d-8660-b686b6421d97', '2d52c7f0-bec6-4b48-b939-2e75055cff47', 'https://placehold.co/600x800?text=Hugo%20Boss%20Bottled', 0, '2026-05-20 02:17:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('515c2a62-c7bc-4152-ae7f-0622db151040', '0d81f84c-66b1-45e7-b7c7-895214b27064', NULL, 'https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male', 0, '2026-05-20 02:18:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('44619d25-3616-4bbf-995c-f9d037e23335', '0d81f84c-66b1-45e7-b7c7-895214b27064', '2e7ed84d-5c64-4dc5-a335-015b5c6ff1ec', 'https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male', 0, '2026-05-20 02:18:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('3d93c9cc-0baf-4b6d-a098-62580a84cc45', '0d81f84c-66b1-45e7-b7c7-895214b27064', '7b61de4c-7b69-42c2-9124-f9ddeb42bc94', 'https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male', 0, '2026-05-20 02:18:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('fb11d16e-d156-45a9-879d-8eb847b08ced', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', NULL, 'https://placehold.co/600x800?text=Creed%20Aventus', 0, '2026-05-20 02:19:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('67e3890f-9076-4503-a2d0-47c2911dae3a', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', 'c05f6cce-30db-4a85-a49e-aff70fae8e11', 'https://placehold.co/600x800?text=Creed%20Aventus', 0, '2026-05-20 02:19:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('12423498-f83b-44ab-9834-52820f8080b9', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', '64c68c15-0915-4b2b-ad9d-f5909c8be3d2', 'https://placehold.co/600x800?text=Creed%20Aventus', 0, '2026-05-20 02:19:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('f01afbb1-0db8-4c4a-ad23-10de59be65b2', '56acb014-ad59-41fb-8a36-048b17ef0c4f', NULL, 'https://placehold.co/600x800?text=Marwa', 0, '2026-05-20 02:20:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('0aa73140-5fe2-48e9-96cc-a3481ab1bb18', '56acb014-ad59-41fb-8a36-048b17ef0c4f', '62ed5c04-2295-4f8e-a304-e1492b032a2c', 'https://placehold.co/600x800?text=Marwa', 0, '2026-05-20 02:20:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b36a3d14-7404-45d7-8e1e-9f7d222cbcfe', '56acb014-ad59-41fb-8a36-048b17ef0c4f', '6ebcfb96-4f86-40a9-b763-59d92672cd6c', 'https://placehold.co/600x800?text=Marwa', 0, '2026-05-20 02:20:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('f76d6f40-6ab6-44a1-85ab-ef8098aad977', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', NULL, 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', 0, '2026-05-20 02:21:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b4b8158f-302e-4488-a1bd-592458bd9b45', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', '13ba3275-1b6f-4f70-9cf0-dcca6292a2f5', 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', 0, '2026-05-20 02:21:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('79b83b7e-31da-4ca8-9581-e79e8807bd3f', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', 'e1c18f00-94cd-48d3-9628-6ebef61f0f3b', 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', 0, '2026-05-20 02:21:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b3519f63-f6f1-411f-b1ee-a1c4b4d334fb', 'd9d64f98-2c79-4a60-984f-4431cf902a98', NULL, 'https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria', 0, '2026-05-20 02:22:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('450f51f9-6ad8-4d5a-980c-983003b95442', 'd9d64f98-2c79-4a60-984f-4431cf902a98', '89da76ab-2448-4f38-a7cc-1111c11b291b', 'https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria', 0, '2026-05-20 02:22:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('41671e65-4535-464a-be78-bcec90c5e93b', 'd9d64f98-2c79-4a60-984f-4431cf902a98', 'f23c01d2-8850-4a9c-b310-cf1f574ecf82', 'https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria', 0, '2026-05-20 02:22:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('9dad47c8-06b5-4f64-bc8a-65e8dccbcd21', 'bfd90953-59f8-4a51-b821-217311801d43', NULL, 'https://placehold.co/600x800?text=Moschino%20Toy%20Girl', 0, '2026-05-20 02:23:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('54dba9f4-2f12-4500-83cd-5287672bd2f0', 'bfd90953-59f8-4a51-b821-217311801d43', '3155317f-c323-4c7c-98ec-2bab7d763dc8', 'https://placehold.co/600x800?text=Moschino%20Toy%20Girl', 0, '2026-05-20 02:23:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('872342a9-062b-4318-b91b-4b7803d20367', 'bfd90953-59f8-4a51-b821-217311801d43', 'caff7445-d661-4d25-9524-6dce0ef04262', 'https://placehold.co/600x800?text=Moschino%20Toy%20Girl', 0, '2026-05-20 02:23:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c6857364-0b5d-448c-ab4d-3ee932665259', '58b02d18-eeca-48c9-8703-34470db8e23a', NULL, 'https://placehold.co/600x800?text=Delilah%20Blanc', 0, '2026-05-20 02:24:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c993ec38-0b02-4439-8232-f215d5cbe910', '58b02d18-eeca-48c9-8703-34470db8e23a', '8435b4a3-2ee8-487f-b926-f9767054a1e9', 'https://placehold.co/600x800?text=Delilah%20Blanc', 0, '2026-05-20 02:24:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('afed65db-b3d6-4834-a9c0-ec2024963208', '58b02d18-eeca-48c9-8703-34470db8e23a', '4748e6b3-9a3f-4e29-8c55-7763bea0fa44', 'https://placehold.co/600x800?text=Delilah%20Blanc', 0, '2026-05-20 02:24:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('8a483169-64c9-48be-ad3d-a68e28a2c91d', '26c1c7e0-9156-40ea-84b9-4dc7f86d250a', NULL, 'https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice', 0, '2026-05-20 02:25:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('cbb5d742-e8dc-40bd-acd0-bc13f800de44', '26c1c7e0-9156-40ea-84b9-4dc7f86d250a', 'b1f4b22f-1d2f-4310-856d-d23ce90b5c3a', 'https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice', 0, '2026-05-20 02:25:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('eedcd613-14f4-4e42-ad0b-23c45c0f3f14', '26c1c7e0-9156-40ea-84b9-4dc7f86d250a', 'a994168b-c4e0-4ed6-a7d4-722cb97026d0', 'https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice', 0, '2026-05-20 02:25:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('361dd9dc-c724-42f1-a320-2972886bf05d', 'a4f896c5-658b-45d0-9848-e695fbfb95ac', NULL, 'https://placehold.co/600x800?text=Mugler%20Alien%20Goddess', 0, '2026-05-20 02:26:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a87be598-7cc6-4aae-baf2-10d0baa4489a', 'a4f896c5-658b-45d0-9848-e695fbfb95ac', '29720e18-8466-488a-9f7d-fea4268af6a5', 'https://placehold.co/600x800?text=Mugler%20Alien%20Goddess', 0, '2026-05-20 02:26:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b63cba01-401c-4c5c-8d8f-fa2a7086169b', 'a4f896c5-658b-45d0-9848-e695fbfb95ac', '726f9b14-6436-4e86-98ba-0c3f6f0449ba', 'https://placehold.co/600x800?text=Mugler%20Alien%20Goddess', 0, '2026-05-20 02:26:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b908d10f-38c3-4386-bdf5-8c0fa43b9b94', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', NULL, 'https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade', 0, '2026-05-20 02:27:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('41834bbb-c14e-48a4-ae09-f25891ce182a', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', '0c7081f9-1815-4b76-8e5b-729534f634d3', 'https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade', 0, '2026-05-20 02:27:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('296d2fc5-75aa-48c0-b244-790b481f9edd', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', '1a4203eb-5aeb-4381-977d-b540ca019c02', 'https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade', 0, '2026-05-20 02:27:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('9e71b89b-b54e-4a0a-bf78-3dc05c4a23fd', '26db82f4-6d9f-4052-9105-4cf50ad1290d', NULL, 'https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady', 0, '2026-05-20 02:28:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a99f5bf6-6382-413a-a676-faead1c4243b', '26db82f4-6d9f-4052-9105-4cf50ad1290d', '4b531288-bbdd-4d56-be98-616cac264c40', 'https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady', 0, '2026-05-20 02:28:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('cca70b0e-6c71-43f2-8a29-84bd845439a0', '26db82f4-6d9f-4052-9105-4cf50ad1290d', '0f6ff087-402b-46a9-9d8a-1a5fe238a288', 'https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady', 0, '2026-05-20 02:28:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b15dbfac-4321-4945-bf7a-9498a431800a', '2a5ed441-95b4-45ec-9a48-904f1bf30620', NULL, 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', 0, '2026-05-20 02:29:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('72e70879-9ee6-47ae-b0ab-19f2ae78d158', '2a5ed441-95b4-45ec-9a48-904f1bf30620', '59721f18-175f-49d7-b514-49b41a7b3074', 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', 0, '2026-05-20 02:29:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('934813f3-8005-4a52-bd5e-e6db9766be03', '2a5ed441-95b4-45ec-9a48-904f1bf30620', '9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927', 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', 0, '2026-05-20 02:29:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('9e89871f-64e6-4d8d-9614-fabb9bebc693', 'e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', NULL, 'https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet', 0, '2026-05-20 02:30:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('88757d32-a25f-4425-b2e9-abe285ac9612', 'e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', '63844ce2-cf26-4052-84ed-815b3ec45bd6', 'https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet', 0, '2026-05-20 02:30:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('0028fc11-39ae-4c72-888b-35f49fd557a2', 'e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', 'f83a15c2-a3ba-4de6-83ef-6c90e5ba0304', 'https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet', 0, '2026-05-20 02:30:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5bf28a35-b234-4b91-8f1b-5da842ed9ce6', '6a932beb-a37d-4912-930e-c1c4af62fb8f', NULL, 'https://placehold.co/600x800?text=YSL%20Black%20Opium', 0, '2026-05-20 02:31:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('2683ed18-17bf-42cb-9545-a54af91a500e', '6a932beb-a37d-4912-930e-c1c4af62fb8f', '94be689d-ef5d-4496-a01f-725495939233', 'https://placehold.co/600x800?text=YSL%20Black%20Opium', 0, '2026-05-20 02:31:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b4b7ddd5-93e8-4055-a24f-8b9b7871b337', '6a932beb-a37d-4912-930e-c1c4af62fb8f', '6f30aa4c-2428-47cd-aa97-95ef24eda252', 'https://placehold.co/600x800?text=YSL%20Black%20Opium', 0, '2026-05-20 02:31:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('4c62378d-c561-46cc-9e3d-048b40ffdbd9', 'd43c066e-9657-4b5f-9b20-68fe20812470', NULL, 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', 0, '2026-05-20 02:32:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5ed359a5-90df-4ca6-a25c-b26f52ad4d96', 'd43c066e-9657-4b5f-9b20-68fe20812470', '0432f31a-95c8-41f6-8dc2-1c13c8448a17', 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', 0, '2026-05-20 02:32:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a4beaf72-31b1-4e5d-a707-ec140f25152c', 'd43c066e-9657-4b5f-9b20-68fe20812470', '5bba52fc-a108-4a46-b608-8a32592f4a33', 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', 0, '2026-05-20 02:32:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5c4179ce-3337-4a19-a53d-886fe4b87db1', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', NULL, 'https://placehold.co/600x800?text=Gucci%20Bloom', 0, '2026-05-20 02:33:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('765c7bb8-c062-4baa-826d-5ce69493faba', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', 'a7d1e750-d328-4e76-8ff4-5101586658c1', 'https://placehold.co/600x800?text=Gucci%20Bloom', 0, '2026-05-20 02:33:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a316cba7-a0ed-4e2d-889f-d176b80d4829', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', 'aa65575d-cdde-4bad-99c6-7f948396f9d4', 'https://placehold.co/600x800?text=Gucci%20Bloom', 0, '2026-05-20 02:33:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('6c8d577d-2e69-47a6-b743-5a2b5b1ac06d', '732e0bfd-751c-435a-8933-50dd2fcdca9d', NULL, 'https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb', 0, '2026-05-20 02:34:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('7ec596b0-70c2-4872-897e-b1d5de41ec31', '732e0bfd-751c-435a-8933-50dd2fcdca9d', '5bfcbc85-54db-4941-94a1-a9d39fa22046', 'https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb', 0, '2026-05-20 02:34:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('fbcc6f1f-e61d-449b-a5ac-eabfbd082132', '732e0bfd-751c-435a-8933-50dd2fcdca9d', '02b7f857-95be-4724-8d7e-5fde22c79e11', 'https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb', 0, '2026-05-20 02:34:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('62ce358b-77ae-492a-a669-cb82f395ca11', 'ec60d584-0a3c-45b7-b6a8-d69a161612a6', NULL, 'https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl', 0, '2026-05-20 02:35:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('d6e9df25-b49d-45a8-a38b-308c05fa2d92', 'ec60d584-0a3c-45b7-b6a8-d69a161612a6', '167a39f3-6d8e-496b-8a40-95939f5f647d', 'https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl', 0, '2026-05-20 02:35:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('25afcd13-98db-480a-be4e-82f91a746bcb', 'ec60d584-0a3c-45b7-b6a8-d69a161612a6', '1c7db1ca-1174-4e45-be6b-4f0265f5651e', 'https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl', 0, '2026-05-20 02:35:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5e2f7028-220a-402b-9992-5b0e40efccea', '221c0656-390c-4056-a57c-59451f361ff5', NULL, 'https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy', 0, '2026-05-20 02:36:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('84955d15-b310-4e7e-9c51-86afb534b56e', '221c0656-390c-4056-a57c-59451f361ff5', '6ffaa546-4ae7-4b14-ad28-833b6c75e9ab', 'https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy', 0, '2026-05-20 02:36:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('1e91b4c2-9a39-495e-955f-98067d0427bf', '221c0656-390c-4056-a57c-59451f361ff5', '3fa9c4c5-02ee-426b-8807-e36c06bd96c5', 'https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy', 0, '2026-05-20 02:36:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('e361d1bf-52ae-4bef-af63-11b39ba7d533', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', NULL, 'https://placehold.co/600x800?text=Burberry%20Her', 0, '2026-05-20 02:37:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('88722416-244d-4fbd-97d1-de7379ca9d4f', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', 'e98bc244-a93f-4318-9f61-cad8b93f88f2', 'https://placehold.co/600x800?text=Burberry%20Her', 0, '2026-05-20 02:37:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('0c168334-9ce7-4d21-a6a8-6024451b9e1c', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', '84a60c25-b0b6-40e6-accf-63c9047dee8f', 'https://placehold.co/600x800?text=Burberry%20Her', 0, '2026-05-20 02:37:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('34e368fa-b0e4-41c9-abbe-340e29b62b68', '0bcd63ed-b433-440d-b46b-bb916da36e69', NULL, 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', 0, '2026-05-20 02:38:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('1d047e04-7c0e-4c4a-a07b-1a9482998cb2', '0bcd63ed-b433-440d-b46b-bb916da36e69', '1ea753c0-a3b1-4ab0-8c1a-bc0e87261bd9', 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', 0, '2026-05-20 02:38:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('8fa630e4-b6a4-4ea2-be70-9e23d7753d48', '0bcd63ed-b433-440d-b46b-bb916da36e69', '538a7dce-df24-4852-98c3-bad7f2ba8d0a', 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', 0, '2026-05-20 02:38:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c132e585-adec-445e-ae01-acb81c39a443', 'dae23ef0-b635-4ffb-8f9b-566233c123c6', NULL, 'https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC', 0, '2026-05-20 02:39:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('2544e208-e953-4d2e-a5e0-75d786f196d5', 'dae23ef0-b635-4ffb-8f9b-566233c123c6', 'c7e76010-9736-4e22-a657-54028521affd', 'https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC', 0, '2026-05-20 02:39:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('09e3824b-542e-4883-be7e-125db86e8fd9', 'dae23ef0-b635-4ffb-8f9b-566233c123c6', '7813f99a-d4bb-46d4-809e-bdee041d5066', 'https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC', 0, '2026-05-20 02:39:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('6e9fac97-5010-404b-9bc3-b22e58c27b41', '848dc0d7-b682-411c-a96e-c8567389f86c', NULL, 'https://placehold.co/600x800?text=Maison%20Asrar%20Majesty', 0, '2026-05-20 02:40:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('3c9a44db-cfae-47ee-b8de-1dc0d5c92dba', '848dc0d7-b682-411c-a96e-c8567389f86c', '28dd552d-56f4-4635-8005-500c497ffe94', 'https://placehold.co/600x800?text=Maison%20Asrar%20Majesty', 0, '2026-05-20 02:40:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('440583d0-0a65-4797-a1b1-30fa82cbf692', '848dc0d7-b682-411c-a96e-c8567389f86c', '46a80e2a-3e2f-4bdc-a95c-0ed2c47cb0b5', 'https://placehold.co/600x800?text=Maison%20Asrar%20Majesty', 0, '2026-05-20 02:40:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('824e1b50-c97b-4ed8-8953-e44792d6b69b', '83e82f4e-aa8c-4968-a84c-4f989e711d90', NULL, 'https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard', 0, '2026-05-20 02:41:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('3bb93bbb-abba-4e6a-b157-f0fd174e26ec', '83e82f4e-aa8c-4968-a84c-4f989e711d90', 'df014722-3d8b-4535-90d6-f8606c492660', 'https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard', 0, '2026-05-20 02:41:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a3c75091-0684-49a8-9cdc-1cc2839a2a3e', '83e82f4e-aa8c-4968-a84c-4f989e711d90', '98304261-658f-4be0-b31e-dec0f542a182', 'https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard', 0, '2026-05-20 02:41:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5f85cc82-917d-45ec-bc9b-1117390c7572', 'c66c66c0-2f28-4873-994b-b622bc6e7c3a', NULL, 'https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun', 0, '2026-05-20 02:42:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('66e8970e-2f73-4485-a85b-8384de0ae133', 'c66c66c0-2f28-4873-994b-b622bc6e7c3a', 'a1cbdd2c-8543-4e1c-9f21-d2bd42ced89e', 'https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun', 0, '2026-05-20 02:42:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c87f96d8-dbdf-4d85-bfd3-91ea62924b6b', 'c66c66c0-2f28-4873-994b-b622bc6e7c3a', 'd483570a-7b09-41cd-8db5-d87c87b0498f', 'https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun', 0, '2026-05-20 02:42:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('0020e809-9b7c-4320-8f89-fa101e003fbe', '113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', NULL, 'https://placehold.co/600x800?text=Alex%20Blue%20Oceanic', 0, '2026-05-20 02:43:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('502e7a93-e360-45a7-8560-1e3d6e56139b', '113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', '1d41457a-a808-4c09-9d23-91372205f132', 'https://placehold.co/600x800?text=Alex%20Blue%20Oceanic', 0, '2026-05-20 02:43:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('cf431e8c-0e22-4653-a72c-0a3a4ef26524', '113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', 'c0806f71-9e18-4b07-9c7b-203a7af13b8b', 'https://placehold.co/600x800?text=Alex%20Blue%20Oceanic', 0, '2026-05-20 02:43:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b4cec269-41e7-4857-b2cc-89ca349431c9', 'afa8f756-ac62-430d-9d4a-f76452001bff', NULL, 'https://placehold.co/600x800?text=Ventana%20EDP', 0, '2026-05-20 02:44:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('28d620db-7220-4a1e-b622-f41fff6710a3', 'afa8f756-ac62-430d-9d4a-f76452001bff', 'c5ad42c0-d646-4b4d-b3d3-d28eeda673b6', 'https://placehold.co/600x800?text=Ventana%20EDP', 0, '2026-05-20 02:44:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5d1e5ff0-103f-410c-9c74-d4a6d3d8d3cf', 'afa8f756-ac62-430d-9d4a-f76452001bff', '53ba95f2-412f-464c-9a4c-aa5cd10b02bc', 'https://placehold.co/600x800?text=Ventana%20EDP', 0, '2026-05-20 02:44:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('bf5c17f4-9097-444b-bc48-425d36f78657', '81021396-8a7b-4965-a4f2-cfbc58d8515b', NULL, 'https://placehold.co/600x800?text=Mandarin%20Sky', 0, '2026-05-20 02:45:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('e5e25b55-8543-4efc-b42f-34bcf534a7bb', '81021396-8a7b-4965-a4f2-cfbc58d8515b', 'd2759ee7-26df-4c2f-920a-653ecec787e7', 'https://placehold.co/600x800?text=Mandarin%20Sky', 0, '2026-05-20 02:45:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('8b8bc4a5-0501-4394-a2a8-2d6d0e19ce4a', '81021396-8a7b-4965-a4f2-cfbc58d8515b', '87b58475-dd42-42ac-bc83-2f29cdb75eba', 'https://placehold.co/600x800?text=Mandarin%20Sky', 0, '2026-05-20 02:45:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('82d476fe-438a-428d-8884-e86335b2bb3c', '2ee10323-1559-43ff-a91d-a58dc7469330', NULL, 'https://placehold.co/600x800?text=SL%20Cedra', 0, '2026-05-20 02:46:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('3c21f195-78a6-4109-bca6-f5aecb74c244', '2ee10323-1559-43ff-a91d-a58dc7469330', '61ab22d5-f4f1-49df-be46-c93ae3fcc610', 'https://placehold.co/600x800?text=SL%20Cedra', 0, '2026-05-20 02:46:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('4d373e79-309d-4ead-ad9f-4561a5c687b1', '2ee10323-1559-43ff-a91d-a58dc7469330', '0b332934-2094-49ec-99b4-e15c1522b08d', 'https://placehold.co/600x800?text=SL%20Cedra', 0, '2026-05-20 02:46:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('6dffe312-e5f9-445e-8070-feda94f2c654', 'c846524a-de53-4d68-96c7-d198ae09ce36', NULL, 'https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud', 0, '2026-05-20 02:47:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('68b7ee4f-34ca-4115-9f5e-4a86c8c4da80', 'c846524a-de53-4d68-96c7-d198ae09ce36', '6eb054e4-da49-41c6-97be-3c81634b8e0e', 'https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud', 0, '2026-05-20 02:47:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a5d25b0e-3b78-4e68-b4e8-42669bef2b81', 'c846524a-de53-4d68-96c7-d198ae09ce36', '88f591cd-31bd-4094-ac91-88961efea613', 'https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud', 0, '2026-05-20 02:47:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('12b7df3c-f13b-4d0e-9c7c-72641267a755', 'f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', NULL, 'https://placehold.co/600x800?text=Replica%20Autumn%20Vibes', 0, '2026-05-20 02:48:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('b14a5ad7-f8da-4ad5-b9b6-4d9c889ebf4b', 'f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', '826c56eb-c404-4454-bc4d-2045049ce352', 'https://placehold.co/600x800?text=Replica%20Autumn%20Vibes', 0, '2026-05-20 02:48:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('1e149835-f7bc-4599-b039-d15ff13196a7', 'f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', 'ee0dd5f8-e63e-4f70-a1a9-d9c03182ecd2', 'https://placehold.co/600x800?text=Replica%20Autumn%20Vibes', 0, '2026-05-20 02:48:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('6079eaa9-5f4e-468a-880b-13a33cde08b6', '4aec5f21-e3fb-4152-958e-782545d2a8f6', NULL, 'https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise', 0, '2026-05-20 02:49:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c64f1c5d-456d-4ac5-9370-9a3cf24858a3', '4aec5f21-e3fb-4152-958e-782545d2a8f6', '16fc8f1a-7ccf-48a1-8357-3819c44549a4', 'https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise', 0, '2026-05-20 02:49:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('243651ad-4595-4099-814a-286f87e0950f', '4aec5f21-e3fb-4152-958e-782545d2a8f6', '98c1190b-fecf-40c4-b791-a43035f7fbac', 'https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise', 0, '2026-05-20 02:49:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('e9ab1c24-82f5-4528-bb55-b885e475ed33', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', NULL, 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', 0, '2026-05-20 02:50:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('db58b208-acce-4a80-b8e3-576e8b91952a', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', '5b865f11-e753-4255-9ecc-07e2c75d34e0', 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', 0, '2026-05-20 02:50:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c35516b1-219e-4673-97c5-2d692e535335', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', 'ac17dfa5-3999-4d7d-bf5d-ee186d1ba345', 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', 0, '2026-05-20 02:50:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('f6a2b1e8-38b1-4b03-bc3f-2d4119b70d89', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', NULL, 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', 0, '2026-05-20 02:51:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('8b738713-9a57-4141-966e-af34561da542', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', '70c4fec0-a59d-4a46-b5a8-9a9299b2f15a', 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', 0, '2026-05-20 02:51:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('10fdcf13-783e-4449-828d-ce7434f707fc', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'a30f2f48-62be-4476-a635-b814d145ca9b', 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', 0, '2026-05-20 02:51:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5c9915d3-21b1-4766-8c69-49ca437a56c0', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', NULL, 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', 0, '2026-05-20 02:52:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('76441015-177e-4216-adf3-72e34bea52a3', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', 'c202e494-b34f-4113-9520-c3276beac3b4', 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', 0, '2026-05-20 02:52:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('708b5f85-c01d-49ad-9923-9f7840852ea7', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', '65642367-30d4-468d-9968-08b9e078f003', 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', 0, '2026-05-20 02:52:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5ae44e7f-17f1-4b00-b6cd-584832650ee9', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', NULL, 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', 0, '2026-05-20 02:53:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('a824b4e0-e2c8-411b-8ba9-76e11d6443fa', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', '9f0edae9-9dab-4400-babd-a02009c0ecc6', 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', 0, '2026-05-20 02:53:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('3922981c-8825-4b93-8a98-2ec034d2cbaa', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', 'ba8fe3c2-c0c1-4510-9e01-f025a6473614', 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', 0, '2026-05-20 02:53:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c29322e3-2c6b-4768-97e4-566fdb7badb2', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', NULL, 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', 0, '2026-05-20 02:54:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('9225f672-8c9d-4884-a1a0-1cff5dfd25e3', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', 'b714f5be-eeee-4574-8522-789a781aef48', 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', 0, '2026-05-20 02:54:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('f443e27f-c45a-4442-98f9-039533c71e9b', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', '4c9f6c90-3b20-4923-bd97-b5f186f277b5', 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', 0, '2026-05-20 02:54:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('214270e8-ae9e-4019-9ae4-bfc82276b3f9', 'a851abaa-c890-45d8-b090-98bb493b9b7c', NULL, 'https://placehold.co/600x800?text=Initio%20Side%20Effect', 0, '2026-05-20 02:55:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('5164ceb7-aa98-4f7f-bce2-d255ffe7e888', 'a851abaa-c890-45d8-b090-98bb493b9b7c', '197d6f0a-1951-428d-b0c0-ad329fb11b11', 'https://placehold.co/600x800?text=Initio%20Side%20Effect', 0, '2026-05-20 02:55:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('c44e37d4-7b61-4d07-a890-195f85a5056e', 'a851abaa-c890-45d8-b090-98bb493b9b7c', '090fda3b-81d0-46db-bb76-0a1d849e7ca5', 'https://placehold.co/600x800?text=Initio%20Side%20Effect', 0, '2026-05-20 02:55:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('d39ffce5-3be8-4541-8581-2928158b9d13', '6debe505-16b4-4327-b348-86bba322d83f', NULL, 'https://placehold.co/600x800?text=Kilian%20Black%20Phantom', 0, '2026-05-20 02:56:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('9cf1f3e4-fdfe-472e-a431-f1230b100a19', '6debe505-16b4-4327-b348-86bba322d83f', '5f41bb46-c8b4-47be-b8f2-2a32fd3da750', 'https://placehold.co/600x800?text=Kilian%20Black%20Phantom', 0, '2026-05-20 02:56:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('2c19a373-8a56-4054-8301-5fe3c91e19a7', '6debe505-16b4-4327-b348-86bba322d83f', '840e24e8-9175-45ce-ae77-c1e740d076d4', 'https://placehold.co/600x800?text=Kilian%20Black%20Phantom', 0, '2026-05-20 02:56:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('38aa5ac8-e38b-4119-a9ce-ff95d921ce9e', '0bd35d17-aac3-44c7-a7b7-87eaed156fd1', NULL, 'https://placehold.co/600x800?text=Amouage%20Interlude', 0, '2026-05-20 02:57:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('adc60837-9ebf-4bb6-ac88-bc8219b54a64', '0bd35d17-aac3-44c7-a7b7-87eaed156fd1', 'b0232984-11bc-4382-a327-b06038efd048', 'https://placehold.co/600x800?text=Amouage%20Interlude', 0, '2026-05-20 02:57:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('91172454-175d-49ad-8fff-1c21a37e2582', '0bd35d17-aac3-44c7-a7b7-87eaed156fd1', 'def96785-312a-421c-8043-c260fd8cdb54', 'https://placehold.co/600x800?text=Amouage%20Interlude', 0, '2026-05-20 02:57:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('49b66dad-31db-4344-8f00-c59ca7901d52', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', NULL, 'https://placehold.co/600x800?text=Xerjoff%20Naxos', 0, '2026-05-20 02:58:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('ab3e9548-14c8-4c11-8ec6-20b1a4d7c6d2', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', '9ee3b023-2849-4679-b121-cc904d13f6b5', 'https://placehold.co/600x800?text=Xerjoff%20Naxos', 0, '2026-05-20 02:58:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('d8048c9a-e249-46e0-af8f-acfc2efb77dd', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', '72588af2-465c-41fa-a002-50cfbfd38f89', 'https://placehold.co/600x800?text=Xerjoff%20Naxos', 0, '2026-05-20 02:58:01');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('8f5cafa7-664d-4013-8339-df2245d061cc', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', NULL, 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', 0, '2026-05-20 02:59:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('eba25fc6-c782-42ac-bd31-cc45cedb0948', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', '8959b4dc-0c94-454c-8a51-3b669a8a7af1', 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', 0, '2026-05-20 02:59:00');
INSERT INTO public.product_images (id, product_id, variant_id, image_url, sort_order, created_at) VALUES ('27c59471-d6c0-4b8d-92b9-c3a3cfb1fdd1', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', 'ac6619af-49ed-4766-a02e-b687f0cef739', 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', 0, '2026-05-20 02:59:01');


--
-- Data for Name: product_option_values; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('1d866217-f341-4e06-a7fa-dbab905dd4a5', 'f1507f1b-94ed-4d8e-af6e-79333018b54f', '5ml (Chiết)', 0, '2026-05-20 02:00:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c442130c-a8d9-4899-89ac-023422ad0cc0', 'f1507f1b-94ed-4d8e-af6e-79333018b54f', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:00:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('2fc419cf-e079-4ed9-b385-2f484aaf91b6', 'c6ae47c4-b5f1-4865-b36e-d6981db08ba0', '5ml (Chiết)', 0, '2026-05-20 02:01:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('6aad807e-b200-49e3-87ff-b9d69c19f66a', 'c6ae47c4-b5f1-4865-b36e-d6981db08ba0', 'Full 80ml (Chính hãng)', 1, '2026-05-20 02:01:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('acafb582-8d6f-4cc7-be36-4693c0a87ea3', '67db3aa3-a2ba-40aa-809d-5d4de693dcc7', '5ml (Chiết)', 0, '2026-05-20 02:02:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c5e5bcf0-9c14-4dcd-95d1-44ddd8960fe3', '67db3aa3-a2ba-40aa-809d-5d4de693dcc7', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:02:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('125e7f21-23cd-4255-a986-35f462485d08', '969a72af-e347-4d24-bfbe-5dac2296226b', '5ml (Chiết)', 0, '2026-05-20 02:03:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('596eb87a-0c46-4950-8bd4-b84aa2fa1cac', '969a72af-e347-4d24-bfbe-5dac2296226b', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:03:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('f0285cc3-6088-495e-8829-647864778c53', '290e1e9d-451e-4048-bcc5-6fe17332e16f', '5ml (Chiết)', 0, '2026-05-20 02:04:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('5cdd6b59-afc5-46b6-a892-d8d0db377ccb', '290e1e9d-451e-4048-bcc5-6fe17332e16f', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:04:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('3dfbac51-eb89-4794-83fc-8006a64751a5', '6f109913-6b59-438d-a793-fa58614ce465', '5ml (Chiết)', 0, '2026-05-20 02:05:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('df1abf39-0b74-4d3c-bc0b-2799d68f21bd', '6f109913-6b59-438d-a793-fa58614ce465', 'Full 125ml (Chính hãng)', 1, '2026-05-20 02:05:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('d248d7b0-f641-4b30-8062-525ea7aeee35', 'f626d053-4a30-473f-becf-0e9ea9781e0a', '5ml (Chiết)', 0, '2026-05-20 02:06:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('564795b4-2d75-45cd-9a6c-4c9c0fd4bb9b', 'f626d053-4a30-473f-becf-0e9ea9781e0a', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:06:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('908e4a39-6d80-416a-ae37-c866939b04b0', '9d6a3b47-a3fd-4738-82c2-b946041bdbb1', '5ml (Chiết)', 0, '2026-05-20 02:07:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c6feef91-bc48-48e4-9567-0408c89a7d7b', '9d6a3b47-a3fd-4738-82c2-b946041bdbb1', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:07:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('ad2cae9d-2f6e-4c0a-8044-75f0bdd27853', 'f8edf143-e124-4638-ba2c-33194ad71775', '5ml (Chiết)', 0, '2026-05-20 02:08:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('12054298-c7b8-479b-be20-b87dee86efa9', 'f8edf143-e124-4638-ba2c-33194ad71775', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:08:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('094cc08e-d21d-4adf-a7e6-00e62bf13f22', 'fd952623-cadb-4ad7-82bd-7f5e50a6038a', '5ml (Chiết)', 0, '2026-05-20 02:09:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('805a45ac-2e01-4f4f-829a-8c88d2ad371c', 'fd952623-cadb-4ad7-82bd-7f5e50a6038a', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:09:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c5e097e8-9293-4d1b-96c0-91c3868d0578', 'b5696747-4ff4-468b-bc63-f91e4ece42fa', '5ml (Chiết)', 0, '2026-05-20 02:10:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('f38c7b3f-c7d8-416d-a3d1-50e3e57c3e48', 'b5696747-4ff4-468b-bc63-f91e4ece42fa', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:10:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('46538d63-e4af-4164-a289-219c41456c55', '5ccbe33d-176c-4e28-b397-eda4beed8316', '5ml (Chiết)', 0, '2026-05-20 02:11:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('a0b823b0-bec1-44d4-a548-ecd7a1585ad0', '5ccbe33d-176c-4e28-b397-eda4beed8316', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:11:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8db6a3d3-10ef-4b77-bb81-a53ae757ab62', '4c366c25-25be-4748-ab10-b5c98eb46eeb', '5ml (Chiết)', 0, '2026-05-20 02:12:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c843f1f6-77d9-4afe-b94a-30466259fcef', '4c366c25-25be-4748-ab10-b5c98eb46eeb', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:12:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c847e646-062a-4983-bb50-27f7815a1b08', 'c796c9db-0321-4e07-806e-0ef5d317c6e1', '5ml (Chiết)', 0, '2026-05-20 02:13:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('660cafc0-a682-4ddd-b5bf-a432e85c95f2', 'c796c9db-0321-4e07-806e-0ef5d317c6e1', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:13:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('0a1d8282-f745-4ed9-ba1a-3cecbfb7715e', '29ecbb89-6ddd-4178-978c-85b31a8adff8', '5ml (Chiết)', 0, '2026-05-20 02:14:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('ece6947c-c3a6-483d-9ae4-162fc9b7b7c5', '29ecbb89-6ddd-4178-978c-85b31a8adff8', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:14:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8a4abf5e-b068-4fb3-9c06-ee2e1fc656f9', '22b7ece0-62e0-483d-a62c-8341142eb5a5', '5ml (Chiết)', 0, '2026-05-20 02:15:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('4d1c94ad-9751-451e-a1c9-fbe6f27e4c00', '22b7ece0-62e0-483d-a62c-8341142eb5a5', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:15:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('a4dc94e5-996a-4a73-b728-ffa57440ec5c', '4e23de4a-2d0c-4ef5-b3e7-744f3ca05810', '5ml (Chiết)', 0, '2026-05-20 02:16:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('99ccbfa2-5539-4835-a785-fb4b462ee300', '4e23de4a-2d0c-4ef5-b3e7-744f3ca05810', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:16:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('82ec44e0-91a0-41e7-830f-333e10385baa', '13c17bed-605a-4423-bd6b-7e2dcd370adf', '5ml (Chiết)', 0, '2026-05-20 02:17:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('6352c5f6-2893-49bf-adff-d4e830026311', '13c17bed-605a-4423-bd6b-7e2dcd370adf', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:17:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('0c46b98c-e268-4fb4-b6c2-c1176995acbe', 'd92c5fbd-91fb-41a7-95ee-9ba1dbdcaa40', '5ml (Chiết)', 0, '2026-05-20 02:18:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('cf0e297d-d371-4d18-93f0-831d7abdeba6', 'd92c5fbd-91fb-41a7-95ee-9ba1dbdcaa40', 'Full 125ml (Chính hãng)', 1, '2026-05-20 02:18:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('3fbd73a3-1a1d-4948-a3c2-85bb8f7d1dec', 'fbddd7ca-f344-4927-a998-7991095485d0', '5ml (Chiết)', 0, '2026-05-20 02:19:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('60c443e4-82d8-4574-a8c0-f85b3e2578b4', 'fbddd7ca-f344-4927-a998-7991095485d0', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:19:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('5f4bb848-7dc4-4c73-a40c-67d4e814fc27', '7cd32c60-c176-4eaa-8187-ea1bae7b59b8', '5ml (Chiết)', 0, '2026-05-20 02:20:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('014fdd94-5167-41ab-a1e1-3b1c061ebf4a', '7cd32c60-c176-4eaa-8187-ea1bae7b59b8', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:20:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('3becf0f9-47f6-4ad4-92ed-642bede99352', 'dae572af-72fc-4f17-975c-ba7a34f0b715', '5ml (Chiết)', 0, '2026-05-20 02:21:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('fd149ed3-b9dc-4354-8c77-84d60dc403c6', 'dae572af-72fc-4f17-975c-ba7a34f0b715', 'Full 90ml (Chính hãng)', 1, '2026-05-20 02:21:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('3e02d633-d7f3-4b88-962c-d50e12848451', '33ce122a-22ec-43c5-b5f0-96e9135609d0', '5ml (Chiết)', 0, '2026-05-20 02:22:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('afa7a9f8-546c-4321-aeea-2a3cfa48f8bb', '33ce122a-22ec-43c5-b5f0-96e9135609d0', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:22:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('12d8c21b-c4fd-40f4-8755-6d110d7fbc83', 'dadbd934-433e-4f28-a225-13033b83ed81', '5ml (Chiết)', 0, '2026-05-20 02:23:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('f520d320-9b1f-4094-b9dd-b86ace06bd82', 'dadbd934-433e-4f28-a225-13033b83ed81', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:23:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('eb128b42-4b07-4db6-910b-b80f047d851e', '91750a6b-3bf5-4b5d-8c46-e8862cb72f19', '5ml (Chiết)', 0, '2026-05-20 02:24:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('57caf7b7-56c8-4e74-9c93-67fa8bcad8f1', '91750a6b-3bf5-4b5d-8c46-e8862cb72f19', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:24:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('aa449df2-ae03-4c84-acfd-5f681684928a', '7853baa2-ad29-49fb-bfd6-ebd7505b1558', '5ml (Chiết)', 0, '2026-05-20 02:25:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('eba9ebdb-3129-45c0-aa28-b8496689700b', '7853baa2-ad29-49fb-bfd6-ebd7505b1558', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:25:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('7c387dc3-58d0-4639-a795-63393291698c', 'eea9d4b4-1f42-4ec8-9257-08ce32c27d68', '5ml (Chiết)', 0, '2026-05-20 02:26:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('3a372caa-4ed1-49e7-96af-1daebdd96ae6', 'eea9d4b4-1f42-4ec8-9257-08ce32c27d68', 'Full 90ml (Chính hãng)', 1, '2026-05-20 02:26:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('1cd58770-c669-41d0-8c1e-348230c921c8', '2147327b-dc14-4196-ab94-d834d96b3791', '5ml (Chiết)', 0, '2026-05-20 02:27:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('2868fd76-73fb-4655-bd21-3aacd91c12f9', '2147327b-dc14-4196-ab94-d834d96b3791', 'Full 75ml (Chính hãng)', 1, '2026-05-20 02:27:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('82d1540a-f8a5-47a0-8526-7e861302e681', '0e781633-b284-450e-bcf3-4126dba48b16', '5ml (Chiết)', 0, '2026-05-20 02:28:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('840df83f-90f1-4835-b636-7c74ba0791aa', '0e781633-b284-450e-bcf3-4126dba48b16', 'Full 80ml (Chính hãng)', 1, '2026-05-20 02:28:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('379def61-600b-42ac-b958-e34c328ba742', 'cc8f1ce2-d1b0-4a69-8208-91e846a6154e', '5ml (Chiết)', 0, '2026-05-20 02:29:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('1ac92658-787f-4222-95a2-c54d3f02d677', 'cc8f1ce2-d1b0-4a69-8208-91e846a6154e', 'Full 50ml (Chính hãng)', 1, '2026-05-20 02:29:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('cf636cf7-69cb-4b60-8bdd-cf282c907133', '1d7844cc-5044-4f7d-803f-3c66fe918a84', '5ml (Chiết)', 0, '2026-05-20 02:30:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('60f292c4-7963-4389-97bf-e60a31a24d63', '1d7844cc-5044-4f7d-803f-3c66fe918a84', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:30:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('272afb3f-8455-49f1-9b76-0d876c22bc7a', 'd6570470-d15c-4abf-b79b-bae92ae534a2', '5ml (Chiết)', 0, '2026-05-20 02:31:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('29b43a7f-77ca-4ef6-b417-4c6bb51b1a18', 'd6570470-d15c-4abf-b79b-bae92ae534a2', 'Full 90ml (Chính hãng)', 1, '2026-05-20 02:31:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('af9b2e1a-98c5-4b84-b6c7-29c7af40762a', 'fc2c590d-f771-4228-9205-22b435e80abe', '5ml (Chiết)', 0, '2026-05-20 02:32:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('113b8182-6cc5-4399-b6e8-f41209e3d7a5', 'fc2c590d-f771-4228-9205-22b435e80abe', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:32:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('0fb7c762-71da-4b89-bfa4-17972f78a835', '461a8b18-fd31-4b4d-8e99-63b18fa5e6d6', '5ml (Chiết)', 0, '2026-05-20 02:33:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('43c9fa0a-77af-453f-9150-b2a522a2f750', '461a8b18-fd31-4b4d-8e99-63b18fa5e6d6', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:33:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('765e473e-b82d-47ce-8fad-00f3b9fbc4a9', '169c56c8-93f1-4b5b-8ac0-c1ac99496ec2', '5ml (Chiết)', 0, '2026-05-20 02:34:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('25f68f7a-7ad4-47b3-91a9-1f6ea8bf4647', '169c56c8-93f1-4b5b-8ac0-c1ac99496ec2', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:34:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c9c2cc55-8e5d-4587-85e0-6940b7cae925', 'af67ae0e-821a-49bb-b34c-eaa8f8d6ddda', '5ml (Chiết)', 0, '2026-05-20 02:35:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c5a0c1ab-8f00-4d5e-8ef3-711bae2c65f6', 'af67ae0e-821a-49bb-b34c-eaa8f8d6ddda', 'Full 80ml (Chính hãng)', 1, '2026-05-20 02:35:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('834ca138-6dde-4ede-b72f-da43c8166f87', 'b2de227b-9f75-45fd-b57e-32830acf7d85', '5ml (Chiết)', 0, '2026-05-20 02:36:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('57ab285b-433e-4ddf-83cd-701a258e2687', 'b2de227b-9f75-45fd-b57e-32830acf7d85', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:36:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8fcda993-dd86-4b66-ae0b-187cea3dd05b', '975304a3-2335-421b-8424-15c9aa21e3cd', '5ml (Chiết)', 0, '2026-05-20 02:37:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('a6eda281-e8eb-4e82-bec5-fc8bbc29fb69', '975304a3-2335-421b-8424-15c9aa21e3cd', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:37:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('ba11b0a7-d770-411b-910c-f48643cc66b9', 'aebe2bc4-6d55-4554-94e9-cde8d812026d', '5ml (Chiết)', 0, '2026-05-20 02:38:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8610d602-072a-4a94-a4d7-446c1c0166b9', 'aebe2bc4-6d55-4554-94e9-cde8d812026d', 'Full 90ml (Chính hãng)', 1, '2026-05-20 02:38:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('9097e991-cd8a-4cc8-a604-52c7c71570e9', 'f8b1fbf3-ac06-42b2-aa12-573d34fd4dc4', '5ml (Chiết)', 0, '2026-05-20 02:39:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('867ebc47-1f47-4663-b281-48c7aa1c717f', 'f8b1fbf3-ac06-42b2-aa12-573d34fd4dc4', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:39:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('894d0550-ed76-43f8-bf1b-361107350463', '7635836a-8acc-4108-9cc0-ea06bb33e398', '5ml (Chiết)', 0, '2026-05-20 02:40:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('1703b8cd-f7eb-45e2-838d-4df27af1f2e8', '7635836a-8acc-4108-9cc0-ea06bb33e398', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:40:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('89a3f87c-f5b8-41a6-a18a-7272b1a292f2', 'd53938ef-9512-4e2c-9bbd-e0d8a1b742b5', '5ml (Chiết)', 0, '2026-05-20 02:41:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('17cbbbfc-66da-40f4-a5f9-0c956b968baf', 'd53938ef-9512-4e2c-9bbd-e0d8a1b742b5', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:41:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('770f7d9c-d2ac-4d03-b6c3-025734a96789', '0b336fad-910a-49dd-b462-5baa0414b919', '5ml (Chiết)', 0, '2026-05-20 02:42:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('d548fb02-b776-46a5-8ac1-83e954d97250', '0b336fad-910a-49dd-b462-5baa0414b919', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:42:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('73453601-0795-4ce1-9f24-d767a7da3330', '32eca597-5b1e-41e6-a6f5-00a647c31498', '5ml (Chiết)', 0, '2026-05-20 02:43:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('de84a40f-2212-4864-94c3-243997f171f0', '32eca597-5b1e-41e6-a6f5-00a647c31498', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:43:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('376250a6-dda3-47e0-b1a9-b30d3cbf3b43', 'b61ef39d-b4d7-4baf-86c6-e466e1c195f6', '5ml (Chiết)', 0, '2026-05-20 02:44:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('32621ca3-4903-455f-bd90-c83eb4f1923c', 'b61ef39d-b4d7-4baf-86c6-e466e1c195f6', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:44:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('4d825276-b106-4e60-a46d-ff47f421b4d7', 'cd46a21a-aa19-48fd-89fb-3460b3eb7685', '5ml (Chiết)', 0, '2026-05-20 02:45:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('48ddad00-cf94-4665-bd14-741843fe28ef', 'cd46a21a-aa19-48fd-89fb-3460b3eb7685', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:45:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('e2dd6862-fc27-497b-9adc-062c729832c6', '2e8e2a5e-1c52-466c-820b-aec53552d5b0', '5ml (Chiết)', 0, '2026-05-20 02:46:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('518c15cd-353c-46d7-8e7d-632ecd7e65c7', '2e8e2a5e-1c52-466c-820b-aec53552d5b0', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:46:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('092018cc-5945-4012-88c1-c0f35978268a', 'aec081ae-0157-4364-9ccd-3cd5776caf82', '5ml (Chiết)', 0, '2026-05-20 02:47:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('29c94131-bd39-405c-ae18-2d4fad9e38f5', 'aec081ae-0157-4364-9ccd-3cd5776caf82', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:47:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('4acdfc5f-7744-46c2-8b57-c66955d48c70', '8d19e63b-8836-4543-92a7-505affa66617', '5ml (Chiết)', 0, '2026-05-20 02:48:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8fca1f13-e141-43bc-b55d-6b73c74cdc7f', '8d19e63b-8836-4543-92a7-505affa66617', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:48:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('65658874-197f-4de9-b9d1-9bc042086921', 'bc9cc3bd-e995-42db-acd1-01539fad8396', '5ml (Chiết)', 0, '2026-05-20 02:49:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('fe64f00c-0b97-40dd-9cf0-963f2fd42c0c', 'bc9cc3bd-e995-42db-acd1-01539fad8396', 'Full 120ml (Chính hãng)', 1, '2026-05-20 02:49:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('11c75995-386d-43e7-994f-2e8d56e2a9b1', 'bd75c340-f1fb-45d7-b0e2-f82491916dfc', '5ml (Chiết)', 0, '2026-05-20 02:50:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('2249959e-48d5-46c4-b821-59eda0db123e', 'bd75c340-f1fb-45d7-b0e2-f82491916dfc', 'Full 70ml (Chính hãng)', 1, '2026-05-20 02:50:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('6009665e-7bf0-4c43-beaa-03a20523c5c9', 'cf290e37-fd63-4457-8cd6-a31b0791c1f6', '5ml (Chiết)', 0, '2026-05-20 02:51:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('182943c3-f0a3-4a0b-b7a0-41a688e21603', 'cf290e37-fd63-4457-8cd6-a31b0791c1f6', 'Full 50ml (Chính hãng)', 1, '2026-05-20 02:51:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('3f642767-08d5-4cdc-8b6d-441d3c998a59', '98d13eb2-be05-4012-9a1e-4f5099af8c26', '5ml (Chiết)', 0, '2026-05-20 02:52:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8d5fd894-8d0e-44e9-a361-06a77793e60a', '98d13eb2-be05-4012-9a1e-4f5099af8c26', 'Full 50ml (Chính hãng)', 1, '2026-05-20 02:52:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('33e37c49-e37a-4beb-9f64-87e6db6ea817', '2b7a85ff-6489-49bc-8597-631044e061d6', '5ml (Chiết)', 0, '2026-05-20 02:53:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('c9bf2a29-5373-45b5-b62e-c3eff22b8af9', '2b7a85ff-6489-49bc-8597-631044e061d6', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:53:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('24061b89-075a-4055-b06f-0100345ef44a', '1b5cc6bb-0a67-4475-9842-4f009e2f56a5', '5ml (Chiết)', 0, '2026-05-20 02:54:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('937d51f1-be9b-4986-b2f2-5f41d6ec9cc2', '1b5cc6bb-0a67-4475-9842-4f009e2f56a5', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:54:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('748fdbf0-f8ba-4bc9-b3a8-0d200f4fd2b0', '20791619-1ac7-491a-b72a-1b80b67e8bce', '5ml (Chiết)', 0, '2026-05-20 02:55:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('190179e6-ddde-4580-94a6-e788b86da8f6', '20791619-1ac7-491a-b72a-1b80b67e8bce', 'Full 90ml (Chính hãng)', 1, '2026-05-20 02:55:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('2b8f0155-4e8e-4404-a2af-612db0970cec', '8e2edafe-535f-4d6d-a147-10e686312ed7', '5ml (Chiết)', 0, '2026-05-20 02:56:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('7296ac0e-6871-4a50-96e7-621b47a296c0', '8e2edafe-535f-4d6d-a147-10e686312ed7', 'Full 50ml (Chính hãng)', 1, '2026-05-20 02:56:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('ccfc7eae-5a67-477d-a277-eafe5b89b0ad', '87ce26bc-2170-488e-b34e-bbe197746580', '5ml (Chiết)', 0, '2026-05-20 02:57:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('b3330c47-3cf8-4322-b39b-0ad1524a3406', '87ce26bc-2170-488e-b34e-bbe197746580', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:57:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('8a3907e5-ec93-4a35-a33a-dcb106666830', 'e16dcdd1-e06e-4328-b190-5551d9827106', '5ml (Chiết)', 0, '2026-05-20 02:58:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('5b91bd42-c002-47ea-a235-cc2572114da9', 'e16dcdd1-e06e-4328-b190-5551d9827106', 'Full 100ml (Chính hãng)', 1, '2026-05-20 02:58:01');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('6a7635f9-8429-4346-9114-04936eb8ef1b', 'd5e33bd3-d6b7-45a7-9daf-67d9d5957ff2', '5ml (Chiết)', 0, '2026-05-20 02:59:00');
INSERT INTO public.product_option_values (id, option_id, value, sort_order, created_at) VALUES ('79c06adf-2cdc-4c8c-9a77-07a2b360e816', 'd5e33bd3-d6b7-45a7-9daf-67d9d5957ff2', 'Full 125ml (Chính hãng)', 1, '2026-05-20 02:59:01');


--
-- Data for Name: product_options; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('f1507f1b-94ed-4d8e-af6e-79333018b54f', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', 'Dung tích', 0, '2026-05-20 02:00:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('c6ae47c4-b5f1-4865-b36e-d6981db08ba0', '87ed6d42-bb70-4019-8fe7-7a3a98c98635', 'Dung tích', 0, '2026-05-20 02:01:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('67db3aa3-a2ba-40aa-809d-5d4de693dcc7', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', 'Dung tích', 0, '2026-05-20 02:02:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('969a72af-e347-4d24-bfbe-5dac2296226b', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', 'Dung tích', 0, '2026-05-20 02:03:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('290e1e9d-451e-4048-bcc5-6fe17332e16f', 'd5e52991-6320-4846-b2a0-acf4c6b8a656', 'Dung tích', 0, '2026-05-20 02:04:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('6f109913-6b59-438d-a793-fa58614ce465', '26c1fbeb-b253-4edc-8a72-98958de5dd8c', 'Dung tích', 0, '2026-05-20 02:05:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('f626d053-4a30-473f-becf-0e9ea9781e0a', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', 'Dung tích', 0, '2026-05-20 02:06:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('9d6a3b47-a3fd-4738-82c2-b946041bdbb1', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'Dung tích', 0, '2026-05-20 02:07:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('f8edf143-e124-4638-ba2c-33194ad71775', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'Dung tích', 0, '2026-05-20 02:08:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('fd952623-cadb-4ad7-82bd-7f5e50a6038a', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', 'Dung tích', 0, '2026-05-20 02:09:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('b5696747-4ff4-468b-bc63-f91e4ece42fa', '74a02642-56b7-43db-ad7d-1ed7e372b415', 'Dung tích', 0, '2026-05-20 02:10:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('5ccbe33d-176c-4e28-b397-eda4beed8316', '5b321fec-cee1-46ed-be92-c3988f76c3d4', 'Dung tích', 0, '2026-05-20 02:11:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('4c366c25-25be-4748-ab10-b5c98eb46eeb', '7a579a1a-1158-457a-ae0b-c0cfb1f5687a', 'Dung tích', 0, '2026-05-20 02:12:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('c796c9db-0321-4e07-806e-0ef5d317c6e1', 'e9626f5a-cc99-46d1-a134-6d3378b87143', 'Dung tích', 0, '2026-05-20 02:13:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('29ecbb89-6ddd-4178-978c-85b31a8adff8', '9a32db47-c8b2-4772-8368-fded5dffd577', 'Dung tích', 0, '2026-05-20 02:14:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('22b7ece0-62e0-483d-a62c-8341142eb5a5', 'cc95980d-b04e-4514-95c8-54d4415f9d48', 'Dung tích', 0, '2026-05-20 02:15:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('4e23de4a-2d0c-4ef5-b3e7-744f3ca05810', '39fdb9b8-338f-47be-b0cd-2a04f8bfac00', 'Dung tích', 0, '2026-05-20 02:16:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('13c17bed-605a-4423-bd6b-7e2dcd370adf', 'c95a8250-9566-467d-8660-b686b6421d97', 'Dung tích', 0, '2026-05-20 02:17:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('d92c5fbd-91fb-41a7-95ee-9ba1dbdcaa40', '0d81f84c-66b1-45e7-b7c7-895214b27064', 'Dung tích', 0, '2026-05-20 02:18:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('fbddd7ca-f344-4927-a998-7991095485d0', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', 'Dung tích', 0, '2026-05-20 02:19:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('7cd32c60-c176-4eaa-8187-ea1bae7b59b8', '56acb014-ad59-41fb-8a36-048b17ef0c4f', 'Dung tích', 0, '2026-05-20 02:20:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('dae572af-72fc-4f17-975c-ba7a34f0b715', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', 'Dung tích', 0, '2026-05-20 02:21:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('33ce122a-22ec-43c5-b5f0-96e9135609d0', 'd9d64f98-2c79-4a60-984f-4431cf902a98', 'Dung tích', 0, '2026-05-20 02:22:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('dadbd934-433e-4f28-a225-13033b83ed81', 'bfd90953-59f8-4a51-b821-217311801d43', 'Dung tích', 0, '2026-05-20 02:23:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('91750a6b-3bf5-4b5d-8c46-e8862cb72f19', '58b02d18-eeca-48c9-8703-34470db8e23a', 'Dung tích', 0, '2026-05-20 02:24:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('7853baa2-ad29-49fb-bfd6-ebd7505b1558', '26c1c7e0-9156-40ea-84b9-4dc7f86d250a', 'Dung tích', 0, '2026-05-20 02:25:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('eea9d4b4-1f42-4ec8-9257-08ce32c27d68', 'a4f896c5-658b-45d0-9848-e695fbfb95ac', 'Dung tích', 0, '2026-05-20 02:26:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('2147327b-dc14-4196-ab94-d834d96b3791', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', 'Dung tích', 0, '2026-05-20 02:27:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('0e781633-b284-450e-bcf3-4126dba48b16', '26db82f4-6d9f-4052-9105-4cf50ad1290d', 'Dung tích', 0, '2026-05-20 02:28:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('cc8f1ce2-d1b0-4a69-8208-91e846a6154e', '2a5ed441-95b4-45ec-9a48-904f1bf30620', 'Dung tích', 0, '2026-05-20 02:29:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('1d7844cc-5044-4f7d-803f-3c66fe918a84', 'e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', 'Dung tích', 0, '2026-05-20 02:30:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('d6570470-d15c-4abf-b79b-bae92ae534a2', '6a932beb-a37d-4912-930e-c1c4af62fb8f', 'Dung tích', 0, '2026-05-20 02:31:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('fc2c590d-f771-4228-9205-22b435e80abe', 'd43c066e-9657-4b5f-9b20-68fe20812470', 'Dung tích', 0, '2026-05-20 02:32:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('461a8b18-fd31-4b4d-8e99-63b18fa5e6d6', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', 'Dung tích', 0, '2026-05-20 02:33:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('169c56c8-93f1-4b5b-8ac0-c1ac99496ec2', '732e0bfd-751c-435a-8933-50dd2fcdca9d', 'Dung tích', 0, '2026-05-20 02:34:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('af67ae0e-821a-49bb-b34c-eaa8f8d6ddda', 'ec60d584-0a3c-45b7-b6a8-d69a161612a6', 'Dung tích', 0, '2026-05-20 02:35:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('b2de227b-9f75-45fd-b57e-32830acf7d85', '221c0656-390c-4056-a57c-59451f361ff5', 'Dung tích', 0, '2026-05-20 02:36:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('975304a3-2335-421b-8424-15c9aa21e3cd', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', 'Dung tích', 0, '2026-05-20 02:37:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('aebe2bc4-6d55-4554-94e9-cde8d812026d', '0bcd63ed-b433-440d-b46b-bb916da36e69', 'Dung tích', 0, '2026-05-20 02:38:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('f8b1fbf3-ac06-42b2-aa12-573d34fd4dc4', 'dae23ef0-b635-4ffb-8f9b-566233c123c6', 'Dung tích', 0, '2026-05-20 02:39:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('7635836a-8acc-4108-9cc0-ea06bb33e398', '848dc0d7-b682-411c-a96e-c8567389f86c', 'Dung tích', 0, '2026-05-20 02:40:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('d53938ef-9512-4e2c-9bbd-e0d8a1b742b5', '83e82f4e-aa8c-4968-a84c-4f989e711d90', 'Dung tích', 0, '2026-05-20 02:41:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('0b336fad-910a-49dd-b462-5baa0414b919', 'c66c66c0-2f28-4873-994b-b622bc6e7c3a', 'Dung tích', 0, '2026-05-20 02:42:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('32eca597-5b1e-41e6-a6f5-00a647c31498', '113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', 'Dung tích', 0, '2026-05-20 02:43:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('b61ef39d-b4d7-4baf-86c6-e466e1c195f6', 'afa8f756-ac62-430d-9d4a-f76452001bff', 'Dung tích', 0, '2026-05-20 02:44:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('cd46a21a-aa19-48fd-89fb-3460b3eb7685', '81021396-8a7b-4965-a4f2-cfbc58d8515b', 'Dung tích', 0, '2026-05-20 02:45:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('2e8e2a5e-1c52-466c-820b-aec53552d5b0', '2ee10323-1559-43ff-a91d-a58dc7469330', 'Dung tích', 0, '2026-05-20 02:46:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('aec081ae-0157-4364-9ccd-3cd5776caf82', 'c846524a-de53-4d68-96c7-d198ae09ce36', 'Dung tích', 0, '2026-05-20 02:47:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('8d19e63b-8836-4543-92a7-505affa66617', 'f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', 'Dung tích', 0, '2026-05-20 02:48:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('bc9cc3bd-e995-42db-acd1-01539fad8396', '4aec5f21-e3fb-4152-958e-782545d2a8f6', 'Dung tích', 0, '2026-05-20 02:49:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('bd75c340-f1fb-45d7-b0e2-f82491916dfc', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', 'Dung tích', 0, '2026-05-20 02:50:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('cf290e37-fd63-4457-8cd6-a31b0791c1f6', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'Dung tích', 0, '2026-05-20 02:51:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('98d13eb2-be05-4012-9a1e-4f5099af8c26', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', 'Dung tích', 0, '2026-05-20 02:52:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('2b7a85ff-6489-49bc-8597-631044e061d6', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', 'Dung tích', 0, '2026-05-20 02:53:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('1b5cc6bb-0a67-4475-9842-4f009e2f56a5', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', 'Dung tích', 0, '2026-05-20 02:54:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('20791619-1ac7-491a-b72a-1b80b67e8bce', 'a851abaa-c890-45d8-b090-98bb493b9b7c', 'Dung tích', 0, '2026-05-20 02:55:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('8e2edafe-535f-4d6d-a147-10e686312ed7', '6debe505-16b4-4327-b348-86bba322d83f', 'Dung tích', 0, '2026-05-20 02:56:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('87ce26bc-2170-488e-b34e-bbe197746580', '0bd35d17-aac3-44c7-a7b7-87eaed156fd1', 'Dung tích', 0, '2026-05-20 02:57:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('e16dcdd1-e06e-4328-b190-5551d9827106', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', 'Dung tích', 0, '2026-05-20 02:58:00');
INSERT INTO public.product_options (id, product_id, name, sort_order, created_at) VALUES ('d5e33bd3-d6b7-45a7-9daf-67d9d5957ff2', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', 'Dung tích', 0, '2026-05-20 02:59:00');


--
-- Data for Name: product_variants; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('f1285350-67c4-45e9-884d-dc18c27e7504', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', 'KHADLAJ-SNOW-5ML', 90000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Khadlaj%20Snow', '2026-05-20 02:00:00', '2026-05-20 02:00:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('49aaa45d-1477-4686-8635-e9a19a7d4fe6', 'dd64372b-6cc6-4303-8b08-0c2c128a4d65', 'KHADLAJ-SNOW-FULL-100ML', 550000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Khadlaj%20Snow', '2026-05-20 02:00:01', '2026-05-20 02:00:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('070bfb26-3db6-458f-8c98-7c5d3fb220a4', '87ed6d42-bb70-4019-8fe7-7a3a98c98635', 'FA-SPICY-AMBER-5ML', 85000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=FA%20Spicy%20Amber', '2026-05-20 02:01:00', '2026-05-20 02:01:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('bd2680e7-1c82-44a4-a05f-c21dd806d144', '87ed6d42-bb70-4019-8fe7-7a3a98c98635', 'FA-SPICY-AMBER-FULL-80ML', 500000.00, NULL, 320.00, true, 'https://placehold.co/600x800?text=FA%20Spicy%20Amber', '2026-05-20 02:01:01', '2026-05-20 02:01:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('c0d3c5fe-2007-49af-8573-d88c9a86d842', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', 'YSL-Y-5ML', 190000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=YSL%20Y', '2026-05-20 02:02:00', '2026-05-20 02:02:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('420c3b4d-65b1-4309-88f3-09e597a97cc2', 'a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', 'YSL-Y-FULL-100ML', 2950000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=YSL%20Y', '2026-05-20 02:02:01', '2026-05-20 02:02:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ae400ed7-63da-433c-afba-ac9f84a756b6', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', 'ARMAF-SUITS-5ML', 95000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Armaf%20Suits', '2026-05-20 02:03:00', '2026-05-20 02:03:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('642e36a9-792d-46d4-8b37-4027d1186d95', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', 'ARMAF-SUITS-FULL-100ML', 600000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Armaf%20Suits', '2026-05-20 02:03:01', '2026-05-20 02:03:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('4052ede9-95d2-41ce-abc8-035f253b558c', 'd5e52991-6320-4846-b2a0-acf4c6b8a656', 'ARMAF-ODY-AQUA-5ML', 90000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Armaf%20Ody%20Aqua', '2026-05-20 02:04:00', '2026-05-20 02:04:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('bac3302a-f4a2-4ca3-bb16-d822dadeee03', 'd5e52991-6320-4846-b2a0-acf4c6b8a656', 'ARMAF-ODY-AQUA-FULL-100ML', 580000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Armaf%20Ody%20Aqua', '2026-05-20 02:04:01', '2026-05-20 02:04:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ba688922-1055-4eee-bec0-63c0db91b0eb', '26c1fbeb-b253-4edc-8a72-98958de5dd8c', 'RALPH-LAUREN-POLO-BLUE-5ML', 160000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue', '2026-05-20 02:05:00', '2026-05-20 02:05:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('e864ec66-bc7d-4ba5-a20b-67461cd4b5e9', '26c1fbeb-b253-4edc-8a72-98958de5dd8c', 'RALPH-LAUREN-POLO-BLUE-FULL-125ML', 2300000.00, NULL, 500.00, true, 'https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue', '2026-05-20 02:05:01', '2026-05-20 02:05:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('3d8c855a-75b5-495e-b3fc-990169a40928', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', 'VERSACE-POUR-HOMME-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', '2026-05-20 02:06:00', '2026-05-20 02:06:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('718d42f3-2d7d-412d-a3c3-80dca0fd26b7', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', 'VERSACE-POUR-HOMME-FULL-100ML', 2150000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', '2026-05-20 02:06:01', '2026-05-20 02:06:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('a0158f25-74dc-4dd2-b03e-2cfda9e7d527', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'MONT-BLANC-EXPLORER-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', '2026-05-20 02:07:00', '2026-05-20 02:07:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('e8a84fed-58c8-4bac-9b7d-53f16ba302df', 'bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'MONT-BLANC-EXPLORER-FULL-100ML', 2250000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', '2026-05-20 02:07:01', '2026-05-20 02:07:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('48161625-7520-414e-88f5-76904fd43bf1', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'DIOR-SAUVAGE-EDP-5ML', 180000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', '2026-05-20 02:08:00', '2026-05-20 02:08:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('e7502d99-03fb-4a74-bc71-5318bd55badf', '0d012afb-33d6-4314-8e5e-d9a777aba5da', 'DIOR-SAUVAGE-EDP-FULL-100ML', 3200000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', '2026-05-20 02:08:01', '2026-05-20 02:08:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('1a9edbee-a89c-4463-a93d-32512968073a', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', 'CHANEL-BLEU-DE-CHANEL-EDP-5ML', 200000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', '2026-05-20 02:09:00', '2026-05-20 02:09:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('73798df9-fc8d-4b86-a082-2c3c56588d07', 'fba1ebd8-aa82-4a9f-8736-8ff80d633e36', 'CHANEL-BLEU-DE-CHANEL-EDP-FULL-100ML', 3400000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', '2026-05-20 02:09:01', '2026-05-20 02:09:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('750a1a95-08fe-41bf-934d-514efeafbf8b', '74a02642-56b7-43db-ad7d-1ed7e372b415', 'GIORGIO-ARMANI-CODE-5ML', 170000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Giorgio%20Armani%20Code', '2026-05-20 02:10:00', '2026-05-20 02:10:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('52cd5c61-76da-4f44-af94-ca763340c98b', '74a02642-56b7-43db-ad7d-1ed7e372b415', 'GIORGIO-ARMANI-CODE-FULL-100ML', 2650000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Giorgio%20Armani%20Code', '2026-05-20 02:10:01', '2026-05-20 02:10:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('7b3b50de-32c9-4456-b206-39328acecf56', '5b321fec-cee1-46ed-be92-c3988f76c3d4', 'DIOR-HOMME-INTENSE-5ML', 210000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Dior%20Homme%20Intense', '2026-05-20 02:11:00', '2026-05-20 02:11:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('4a45bdee-9e27-495f-a58e-56db4aa15c79', '5b321fec-cee1-46ed-be92-c3988f76c3d4', 'DIOR-HOMME-INTENSE-FULL-100ML', 3300000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Dior%20Homme%20Intense', '2026-05-20 02:11:01', '2026-05-20 02:11:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('a07f9932-7305-485d-8d43-82b1b198275b', '7a579a1a-1158-457a-ae0b-c0cfb1f5687a', 'TOM-FORD-NOIR-EXTREME-5ML', 280000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme', '2026-05-20 02:12:00', '2026-05-20 02:12:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('136496f9-2e83-4aeb-8f8b-327d4426d7fa', '7a579a1a-1158-457a-ae0b-c0cfb1f5687a', 'TOM-FORD-NOIR-EXTREME-FULL-100ML', 4800000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme', '2026-05-20 02:12:01', '2026-05-20 02:12:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('2606219b-9976-48b9-b49e-29b92c667f24', 'e9626f5a-cc99-46d1-a134-6d3378b87143', 'PRADA-LUNA-ROSSA-CARBON-5ML', 170000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon', '2026-05-20 02:13:00', '2026-05-20 02:13:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ea7ca8bc-4283-4aac-8bac-ab4aaf06f279', 'e9626f5a-cc99-46d1-a134-6d3378b87143', 'PRADA-LUNA-ROSSA-CARBON-FULL-100ML', 2500000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon', '2026-05-20 02:13:01', '2026-05-20 02:13:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ce5a2335-54ef-4536-9177-888325e6f9b7', '9a32db47-c8b2-4772-8368-fded5dffd577', 'GIORGIO-ARMANI-ACQUA-DI-GIO-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2', '2026-05-20 02:14:00', '2026-05-20 02:14:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('45022b18-9eff-4ce9-80dc-62f79a83559b', '9a32db47-c8b2-4772-8368-fded5dffd577', 'GIORGIO-ARMANI-ACQUA-DI-GIO-FULL-100ML', 2200000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2', '2026-05-20 02:14:01', '2026-05-20 02:14:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('b3d26471-6192-4cbb-b4e8-078b40813a6e', 'cc95980d-b04e-4514-95c8-54d4415f9d48', 'YSL-LA-NUIT-DE-L-HOMME-5ML', 160000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme', '2026-05-20 02:15:00', '2026-05-20 02:15:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('4a6a4366-182a-4de4-acf1-3dee5891a3ee', 'cc95980d-b04e-4514-95c8-54d4415f9d48', 'YSL-LA-NUIT-DE-L-HOMME-FULL-100ML', 2150000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme', '2026-05-20 02:15:01', '2026-05-20 02:15:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('3a105e14-cf3f-4500-9e90-f2ed987ec8c1', '39fdb9b8-338f-47be-b0cd-2a04f8bfac00', 'BURBERRY-HERO-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Burberry%20Hero', '2026-05-20 02:16:00', '2026-05-20 02:16:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('60122ec7-cc81-48d5-a901-69955b074b53', '39fdb9b8-338f-47be-b0cd-2a04f8bfac00', 'BURBERRY-HERO-FULL-100ML', 2150000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Burberry%20Hero', '2026-05-20 02:16:01', '2026-05-20 02:16:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('6edb212e-3124-44b9-9a54-13a07ef2db9a', 'c95a8250-9566-467d-8660-b686b6421d97', 'HUGO-BOSS-BOTTLED-5ML', 140000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Hugo%20Boss%20Bottled', '2026-05-20 02:17:00', '2026-05-20 02:17:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('2d52c7f0-bec6-4b48-b939-2e75055cff47', 'c95a8250-9566-467d-8660-b686b6421d97', 'HUGO-BOSS-BOTTLED-FULL-100ML', 1950000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Hugo%20Boss%20Bottled', '2026-05-20 02:17:01', '2026-05-20 02:17:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('2e7ed84d-5c64-4dc5-a335-015b5c6ff1ec', '0d81f84c-66b1-45e7-b7c7-895214b27064', 'JEAN-PAUL-GAULTIER-LE-MALE-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male', '2026-05-20 02:18:00', '2026-05-20 02:18:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('7b61de4c-7b69-42c2-9124-f9ddeb42bc94', '0d81f84c-66b1-45e7-b7c7-895214b27064', 'JEAN-PAUL-GAULTIER-LE-MALE-FULL-125ML', 2300000.00, NULL, 500.00, true, 'https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male', '2026-05-20 02:18:01', '2026-05-20 02:18:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('c05f6cce-30db-4a85-a49e-aff70fae8e11', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', 'CREED-AVENTUS-5ML', 350000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Creed%20Aventus', '2026-05-20 02:19:00', '2026-05-20 02:19:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('64c68c15-0915-4b2b-ad9d-f5909c8be3d2', 'f1e96a61-3654-41cf-a4eb-69b038bb68de', 'CREED-AVENTUS-FULL-100ML', 6800000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Creed%20Aventus', '2026-05-20 02:19:01', '2026-05-20 02:19:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('62ed5c04-2295-4f8e-a304-e1492b032a2c', '56acb014-ad59-41fb-8a36-048b17ef0c4f', 'MARWA-5ML', 80000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Marwa', '2026-05-20 02:20:00', '2026-05-20 02:20:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('6ebcfb96-4f86-40a9-b763-59d92672cd6c', '56acb014-ad59-41fb-8a36-048b17ef0c4f', 'MARWA-FULL-100ML', 520000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Marwa', '2026-05-20 02:20:01', '2026-05-20 02:20:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('13ba3275-1b6f-4f70-9cf0-dcca6292a2f5', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', 'NARCISO-RODRIGUEZ-MUSC-NOIR-ROSE-5ML', 190000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', '2026-05-20 02:21:00', '2026-05-20 02:21:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('e1c18f00-94cd-48d3-9628-6ebef61f0f3b', 'c83a918e-66e7-405e-ad0c-71fbfc94da2d', 'NARCISO-RODRIGUEZ-MUSC-NOIR-ROSE-FULL-90ML', 2750000.00, NULL, 360.00, true, 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', '2026-05-20 02:21:01', '2026-05-20 02:21:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('89da76ab-2448-4f38-a7cc-1111c11b291b', 'd9d64f98-2c79-4a60-984f-4431cf902a98', 'CALVIN-KLEIN-EUPHORIA-5ML', 140000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria', '2026-05-20 02:22:00', '2026-05-20 02:22:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('f23c01d2-8850-4a9c-b310-cf1f574ecf82', 'd9d64f98-2c79-4a60-984f-4431cf902a98', 'CALVIN-KLEIN-EUPHORIA-FULL-100ML', 1850000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria', '2026-05-20 02:22:01', '2026-05-20 02:22:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('3155317f-c323-4c7c-98ec-2bab7d763dc8', 'bfd90953-59f8-4a51-b821-217311801d43', 'MOSCHINO-TOY-GIRL-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Moschino%20Toy%20Girl', '2026-05-20 02:23:00', '2026-05-20 02:23:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('caff7445-d661-4d25-9524-6dce0ef04262', 'bfd90953-59f8-4a51-b821-217311801d43', 'MOSCHINO-TOY-GIRL-FULL-100ML', 2150000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Moschino%20Toy%20Girl', '2026-05-20 02:23:01', '2026-05-20 02:23:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('8435b4a3-2ee8-487f-b926-f9767054a1e9', '58b02d18-eeca-48c9-8703-34470db8e23a', 'DELILAH-BLANC-5ML', 85000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Delilah%20Blanc', '2026-05-20 02:24:00', '2026-05-20 02:24:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('4748e6b3-9a3f-4e29-8c55-7763bea0fa44', '58b02d18-eeca-48c9-8703-34470db8e23a', 'DELILAH-BLANC-FULL-100ML', 520000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Delilah%20Blanc', '2026-05-20 02:24:01', '2026-05-20 02:24:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('b1f4b22f-1d2f-4310-856d-d23ce90b5c3a', '26c1c7e0-9156-40ea-84b9-4dc7f86d250a', 'DOLCE-GABBANA-L-IMPERATRICE-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice', '2026-05-20 02:25:00', '2026-05-20 02:25:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('a994168b-c4e0-4ed6-a7d4-722cb97026d0', '26c1c7e0-9156-40ea-84b9-4dc7f86d250a', 'DOLCE-GABBANA-L-IMPERATRICE-FULL-100ML', 1950000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice', '2026-05-20 02:25:01', '2026-05-20 02:25:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('29720e18-8466-488a-9f7d-fea4268af6a5', 'a4f896c5-658b-45d0-9848-e695fbfb95ac', 'MUGLER-ALIEN-GODDESS-5ML', 180000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Mugler%20Alien%20Goddess', '2026-05-20 02:26:00', '2026-05-20 02:26:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('726f9b14-6436-4e86-98ba-0c3f6f0449ba', 'a4f896c5-658b-45d0-9848-e695fbfb95ac', 'MUGLER-ALIEN-GODDESS-FULL-90ML', 2850000.00, NULL, 360.00, true, 'https://placehold.co/600x800?text=Mugler%20Alien%20Goddess', '2026-05-20 02:26:01', '2026-05-20 02:26:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('0c7081f9-1815-4b76-8e5b-729534f634d3', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', 'CHLOE-NOMADE-5ML', 180000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade', '2026-05-20 02:27:00', '2026-05-20 02:27:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('1a4203eb-5aeb-4381-977d-b540ca019c02', 'b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', 'CHLOE-NOMADE-FULL-75ML', 2700000.00, NULL, 300.00, true, 'https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade', '2026-05-20 02:27:01', '2026-05-20 02:27:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('4b531288-bbdd-4d56-be98-616cac264c40', '26db82f4-6d9f-4052-9105-4cf50ad1290d', 'PACO-RABANNE-1-MILLION-LADY-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady', '2026-05-20 02:28:00', '2026-05-20 02:28:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('0f6ff087-402b-46a9-9d8a-1a5fe238a288', '26db82f4-6d9f-4052-9105-4cf50ad1290d', 'PACO-RABANNE-1-MILLION-LADY-FULL-80ML', 2050000.00, NULL, 320.00, true, 'https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady', '2026-05-20 02:28:01', '2026-05-20 02:28:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('59721f18-175f-49d7-b514-49b41a7b3074', '2a5ed441-95b4-45ec-9a48-904f1bf30620', 'CHANEL-COCO-MADEMOISELLE-5ML', 210000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', '2026-05-20 02:29:00', '2026-05-20 02:29:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927', '2a5ed441-95b4-45ec-9a48-904f1bf30620', 'CHANEL-COCO-MADEMOISELLE-FULL-50ML', 3100000.00, NULL, 200.00, true, 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', '2026-05-20 02:29:01', '2026-05-20 02:29:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('63844ce2-cf26-4052-84ed-815b3ec45bd6', 'e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', 'DIOR-MISS-DIOR-BLOOMING-BOUQUET-5ML', 170000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet', '2026-05-20 02:30:00', '2026-05-20 02:30:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('f83a15c2-a3ba-4de6-83ef-6c90e5ba0304', 'e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', 'DIOR-MISS-DIOR-BLOOMING-BOUQUET-FULL-100ML', 2750000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet', '2026-05-20 02:30:01', '2026-05-20 02:30:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('94be689d-ef5d-4496-a01f-725495939233', '6a932beb-a37d-4912-930e-c1c4af62fb8f', 'YSL-BLACK-OPIUM-5ML', 190000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=YSL%20Black%20Opium', '2026-05-20 02:31:00', '2026-05-20 02:31:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('6f30aa4c-2428-47cd-aa97-95ef24eda252', '6a932beb-a37d-4912-930e-c1c4af62fb8f', 'YSL-BLACK-OPIUM-FULL-90ML', 2900000.00, NULL, 360.00, true, 'https://placehold.co/600x800?text=YSL%20Black%20Opium', '2026-05-20 02:31:01', '2026-05-20 02:31:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('0432f31a-95c8-41f6-8dc2-1c13c8448a17', 'd43c066e-9657-4b5f-9b20-68fe20812470', 'LANCOME-LA-VIE-EST-BELLE-5ML', 160000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', '2026-05-20 02:32:00', '2026-05-20 02:32:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('5bba52fc-a108-4a46-b608-8a32592f4a33', 'd43c066e-9657-4b5f-9b20-68fe20812470', 'LANCOME-LA-VIE-EST-BELLE-FULL-100ML', 2350000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', '2026-05-20 02:32:01', '2026-05-20 02:32:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('a7d1e750-d328-4e76-8ff4-5101586658c1', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', 'GUCCI-BLOOM-5ML', 180000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Gucci%20Bloom', '2026-05-20 02:33:00', '2026-05-20 02:33:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('aa65575d-cdde-4bad-99c6-7f948396f9d4', 'f0ec8fce-7b09-4e68-8751-246df9ec6309', 'GUCCI-BLOOM-FULL-100ML', 2650000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Gucci%20Bloom', '2026-05-20 02:33:01', '2026-05-20 02:33:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('5bfcbc85-54db-4941-94a1-a9d39fa22046', '732e0bfd-751c-435a-8933-50dd2fcdca9d', 'VIKTOR-ROLF-FLOWERBOMB-5ML', 200000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb', '2026-05-20 02:34:00', '2026-05-20 02:34:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('02b7f857-95be-4724-8d7e-5fde22c79e11', '732e0bfd-751c-435a-8933-50dd2fcdca9d', 'VIKTOR-ROLF-FLOWERBOMB-FULL-100ML', 3050000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb', '2026-05-20 02:34:01', '2026-05-20 02:34:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('167a39f3-6d8e-496b-8a40-95939f5f647d', 'ec60d584-0a3c-45b7-b6a8-d69a161612a6', 'CAROLINA-HERRERA-GOOD-GIRL-5ML', 190000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl', '2026-05-20 02:35:00', '2026-05-20 02:35:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('1c7db1ca-1174-4e45-be6b-4f0265f5651e', 'ec60d584-0a3c-45b7-b6a8-d69a161612a6', 'CAROLINA-HERRERA-GOOD-GIRL-FULL-80ML', 2950000.00, NULL, 320.00, true, 'https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl', '2026-05-20 02:35:01', '2026-05-20 02:35:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('6ffaa546-4ae7-4b14-ad28-833b6c75e9ab', '221c0656-390c-4056-a57c-59451f361ff5', 'MARC-JACOBS-DAISY-5ML', 150000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy', '2026-05-20 02:36:00', '2026-05-20 02:36:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('3fa9c4c5-02ee-426b-8807-e36c06bd96c5', '221c0656-390c-4056-a57c-59451f361ff5', 'MARC-JACOBS-DAISY-FULL-100ML', 2050000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy', '2026-05-20 02:36:01', '2026-05-20 02:36:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('e98bc244-a93f-4318-9f61-cad8b93f88f2', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', 'BURBERRY-HER-5ML', 160000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Burberry%20Her', '2026-05-20 02:37:00', '2026-05-20 02:37:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('84a60c25-b0b6-40e6-accf-63c9047dee8f', '35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', 'BURBERRY-HER-FULL-100ML', 2250000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Burberry%20Her', '2026-05-20 02:37:01', '2026-05-20 02:37:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('1ea753c0-a3b1-4ab0-8c1a-bc0e87261bd9', '0bcd63ed-b433-440d-b46b-bb916da36e69', 'VERSACE-BRIGHT-CRYSTAL-5ML', 140000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', '2026-05-20 02:38:00', '2026-05-20 02:38:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('538a7dce-df24-4852-98c3-bad7f2ba8d0a', '0bcd63ed-b433-440d-b46b-bb916da36e69', 'VERSACE-BRIGHT-CRYSTAL-FULL-90ML', 1950000.00, NULL, 360.00, true, 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', '2026-05-20 02:38:01', '2026-05-20 02:38:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('c7e76010-9736-4e22-a657-54028521affd', 'dae23ef0-b635-4ffb-8f9b-566233c123c6', 'GIORGIO-ARMANI-SI-5ML', 190000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC', '2026-05-20 02:39:00', '2026-05-20 02:39:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('7813f99a-d4bb-46d4-809e-bdee041d5066', 'dae23ef0-b635-4ffb-8f9b-566233c123c6', 'GIORGIO-ARMANI-SI-FULL-100ML', 2900000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC', '2026-05-20 02:39:01', '2026-05-20 02:39:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('28dd552d-56f4-4635-8005-500c497ffe94', '848dc0d7-b682-411c-a96e-c8567389f86c', 'MAISON-ASRAR-MAJESTY-5ML', 120000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Maison%20Asrar%20Majesty', '2026-05-20 02:40:00', '2026-05-20 02:40:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('46a80e2a-3e2f-4bdc-a95c-0ed2c47cb0b5', '848dc0d7-b682-411c-a96e-c8567389f86c', 'MAISON-ASRAR-MAJESTY-FULL-100ML', 750000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Maison%20Asrar%20Majesty', '2026-05-20 02:40:01', '2026-05-20 02:40:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('df014722-3d8b-4535-90d6-f8606c492660', '83e82f4e-aa8c-4968-a84c-4f989e711d90', 'MAISON-ASRAR-VANGUARD-5ML', 120000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard', '2026-05-20 02:41:00', '2026-05-20 02:41:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('98304261-658f-4be0-b31e-dec0f542a182', '83e82f4e-aa8c-4968-a84c-4f989e711d90', 'MAISON-ASRAR-VANGUARD-FULL-100ML', 750000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard', '2026-05-20 02:41:01', '2026-05-20 02:41:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('a1cbdd2c-8543-4e1c-9f21-d2bd42ced89e', 'c66c66c0-2f28-4873-994b-b622bc6e7c3a', 'BLACK-PAW-BU-ZHI-CHUN-5ML', 110000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun', '2026-05-20 02:42:00', '2026-05-20 02:42:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('d483570a-7b09-41cd-8db5-d87c87b0498f', 'c66c66c0-2f28-4873-994b-b622bc6e7c3a', 'BLACK-PAW-BU-ZHI-CHUN-FULL-100ML', 650000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun', '2026-05-20 02:42:01', '2026-05-20 02:42:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('1d41457a-a808-4c09-9d23-91372205f132', '113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', 'ALEX-BLUE-OCEANIC-5ML', 85000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Alex%20Blue%20Oceanic', '2026-05-20 02:43:00', '2026-05-20 02:43:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('c0806f71-9e18-4b07-9c7b-203a7af13b8b', '113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', 'ALEX-BLUE-OCEANIC-FULL-100ML', 520000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Alex%20Blue%20Oceanic', '2026-05-20 02:43:01', '2026-05-20 02:43:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('c5ad42c0-d646-4b4d-b3d3-d28eeda673b6', 'afa8f756-ac62-430d-9d4a-f76452001bff', 'VENTANA-EDP-5ML', 90000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Ventana%20EDP', '2026-05-20 02:44:00', '2026-05-20 02:44:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('53ba95f2-412f-464c-9a4c-aa5cd10b02bc', 'afa8f756-ac62-430d-9d4a-f76452001bff', 'VENTANA-EDP-FULL-100ML', 560000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Ventana%20EDP', '2026-05-20 02:44:01', '2026-05-20 02:44:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('d2759ee7-26df-4c2f-920a-653ecec787e7', '81021396-8a7b-4965-a4f2-cfbc58d8515b', 'MANDARIN-SKY-5ML', 85000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Mandarin%20Sky', '2026-05-20 02:45:00', '2026-05-20 02:45:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('87b58475-dd42-42ac-bc83-2f29cdb75eba', '81021396-8a7b-4965-a4f2-cfbc58d8515b', 'MANDARIN-SKY-FULL-100ML', 530000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Mandarin%20Sky', '2026-05-20 02:45:01', '2026-05-20 02:45:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('61ab22d5-f4f1-49df-be46-c93ae3fcc610', '2ee10323-1559-43ff-a91d-a58dc7469330', 'SL-CEDRA-5ML', 90000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=SL%20Cedra', '2026-05-20 02:46:00', '2026-05-20 02:46:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('0b332934-2094-49ec-99b4-e15c1522b08d', '2ee10323-1559-43ff-a91d-a58dc7469330', 'SL-CEDRA-FULL-100ML', 550000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=SL%20Cedra', '2026-05-20 02:46:01', '2026-05-20 02:46:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('6eb054e4-da49-41c6-97be-3c81634b8e0e', 'c846524a-de53-4d68-96c7-d198ae09ce36', 'CLEAN-RESERVE-SUEDE-OUD-5ML', 220000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud', '2026-05-20 02:47:00', '2026-05-20 02:47:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('88f591cd-31bd-4094-ac91-88961efea613', 'c846524a-de53-4d68-96c7-d198ae09ce36', 'CLEAN-RESERVE-SUEDE-OUD-FULL-100ML', 3200000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud', '2026-05-20 02:47:01', '2026-05-20 02:47:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('826c56eb-c404-4454-bc4d-2045049ce352', 'f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', 'REPLICA-AUTUMN-VIBES-5ML', 230000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Replica%20Autumn%20Vibes', '2026-05-20 02:48:00', '2026-05-20 02:48:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ee0dd5f8-e63e-4f70-a1a9-d9c03182ecd2', 'f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', 'REPLICA-AUTUMN-VIBES-FULL-100ML', 3300000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Replica%20Autumn%20Vibes', '2026-05-20 02:48:01', '2026-05-20 02:48:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('16fc8f1a-7ccf-48a1-8357-3819c44549a4', '4aec5f21-e3fb-4152-958e-782545d2a8f6', 'MANCERA-CEDRAT-BOISE-5ML', 260000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise', '2026-05-20 02:49:00', '2026-05-20 02:49:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('98c1190b-fecf-40c4-b791-a43035f7fbac', '4aec5f21-e3fb-4152-958e-782545d2a8f6', 'MANCERA-CEDRAT-BOISE-FULL-120ML', 4200000.00, NULL, 480.00, true, 'https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise', '2026-05-20 02:49:01', '2026-05-20 02:49:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('5b865f11-e753-4255-9ecc-07e2c75d34e0', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', 'MAISON-FRANCIS-KURKDJIAN-BACCARAT-ROUGE-540-5ML', 420000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', '2026-05-20 02:50:00', '2026-05-20 02:50:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ac17dfa5-3999-4d7d-bf5d-ee186d1ba345', 'ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', 'MAISON-FRANCIS-KURKDJIAN-BACCARAT-ROUGE-540-FULL-70ML', 7800000.00, NULL, 280.00, true, 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', '2026-05-20 02:50:01', '2026-05-20 02:50:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('70c4fec0-a59d-4a46-b5a8-9a9299b2f15a', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'LE-LABO-SANTAL-33-5ML', 350000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', '2026-05-20 02:51:00', '2026-05-20 02:51:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('a30f2f48-62be-4476-a635-b814d145ca9b', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'LE-LABO-SANTAL-33-FULL-50ML', 5200000.00, NULL, 200.00, true, 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', '2026-05-20 02:51:01', '2026-05-20 02:51:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('c202e494-b34f-4113-9520-c3276beac3b4', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', 'TOM-FORD-OUD-WOOD-5ML', 320000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', '2026-05-20 02:52:00', '2026-05-20 02:52:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('65642367-30d4-468d-9968-08b9e078f003', '90dd33e5-cce3-4294-b3ac-13c703d2fb5f', 'TOM-FORD-OUD-WOOD-FULL-50ML', 5800000.00, NULL, 200.00, true, 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', '2026-05-20 02:52:01', '2026-05-20 02:52:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('9f0edae9-9dab-4400-babd-a02009c0ecc6', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', 'JO-MALONE-WOOD-SAGE-SEA-SALT-5ML', 230000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', '2026-05-20 02:53:00', '2026-05-20 02:53:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ba8fe3c2-c0c1-4510-9e01-f025a6473614', 'f851d448-b28d-49b0-a685-9c4c0bd562c2', 'JO-MALONE-WOOD-SAGE-SEA-SALT-FULL-100ML', 3400000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', '2026-05-20 02:53:01', '2026-05-20 02:53:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('b714f5be-eeee-4574-8522-789a781aef48', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', 'BYREDO-GYPSY-WATER-5ML', 290000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', '2026-05-20 02:54:00', '2026-05-20 02:54:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('4c9f6c90-3b20-4923-bd97-b5f186f277b5', 'd7bc6d2e-6dc0-48a8-80ca-b23731656bc2', 'BYREDO-GYPSY-WATER-FULL-100ML', 4900000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', '2026-05-20 02:54:01', '2026-05-20 02:54:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('197d6f0a-1951-428d-b0c0-ad329fb11b11', 'a851abaa-c890-45d8-b090-98bb493b9b7c', 'INITIO-SIDE-EFFECT-5ML', 340000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Initio%20Side%20Effect', '2026-05-20 02:55:00', '2026-05-20 02:55:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('090fda3b-81d0-46db-bb76-0a1d849e7ca5', 'a851abaa-c890-45d8-b090-98bb493b9b7c', 'INITIO-SIDE-EFFECT-FULL-90ML', 6200000.00, NULL, 360.00, true, 'https://placehold.co/600x800?text=Initio%20Side%20Effect', '2026-05-20 02:55:01', '2026-05-20 02:55:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('5f41bb46-c8b4-47be-b8f2-2a32fd3da750', '6debe505-16b4-4327-b348-86bba322d83f', 'KILIAN-BLACK-PHANTOM-5ML', 330000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Kilian%20Black%20Phantom', '2026-05-20 02:56:00', '2026-05-20 02:56:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('840e24e8-9175-45ce-ae77-c1e740d076d4', '6debe505-16b4-4327-b348-86bba322d83f', 'KILIAN-BLACK-PHANTOM-FULL-50ML', 6900000.00, NULL, 200.00, true, 'https://placehold.co/600x800?text=Kilian%20Black%20Phantom', '2026-05-20 02:56:01', '2026-05-20 02:56:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('b0232984-11bc-4382-a327-b06038efd048', '0bd35d17-aac3-44c7-a7b7-87eaed156fd1', 'AMOUAGE-INTERLUDE-5ML', 350000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Amouage%20Interlude', '2026-05-20 02:57:00', '2026-05-20 02:57:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('def96785-312a-421c-8043-c260fd8cdb54', '0bd35d17-aac3-44c7-a7b7-87eaed156fd1', 'AMOUAGE-INTERLUDE-FULL-100ML', 7200000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Amouage%20Interlude', '2026-05-20 02:57:01', '2026-05-20 02:57:01', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('9ee3b023-2849-4679-b121-cc904d13f6b5', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', 'XERJOFF-NAXOS-5ML', 360000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Xerjoff%20Naxos', '2026-05-20 02:58:00', '2026-05-20 02:58:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('72588af2-465c-41fa-a002-50cfbfd38f89', '8f206d54-f1e1-47c7-8b95-00b9c8685c23', 'XERJOFF-NAXOS-FULL-100ML', 7500000.00, NULL, 400.00, true, 'https://placehold.co/600x800?text=Xerjoff%20Naxos', '2026-05-20 02:58:01', '2026-05-20 02:58:01', 'percent', 25.00);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('8959b4dc-0c94-454c-8a51-3b669a8a7af1', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', 'PARFUMS-DE-MARLY-LAYTON-5ML', 300000.00, NULL, 30.00, true, 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', '2026-05-20 02:59:00', '2026-05-20 02:59:00', 'manual', NULL);
INSERT INTO public.product_variants (id, product_id, sku, price, compare_price, weight, is_active, image_url, created_at, updated_at, price_mode, markup_percent) VALUES ('ac6619af-49ed-4766-a02e-b687f0cef739', 'd0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', 'PARFUMS-DE-MARLY-LAYTON-FULL-125ML', 5600000.00, NULL, 500.00, true, 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', '2026-05-20 02:59:01', '2026-05-20 02:59:01', 'manual', NULL);


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('dd64372b-6cc6-4303-8b08-0c2c128a4d65', 'Khadlaj Snow', 'khadlaj-snow', 'Khadlaj Snow – chính hãng, có bản chiết 5ml và full size 100ml.', 90000.00, NULL, 'NH-001', '["https://placehold.co/600x800?text=Khadlaj%20Snow"]', 'https://placehold.co/600x800?text=Khadlaj%20Snow', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'dd22d720-c0cd-4505-8f4d-2f3abcbde784', false, true, 'active', '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('87ed6d42-bb70-4019-8fe7-7a3a98c98635', 'FA Spicy Amber', 'fa-spicy-amber', 'FA Spicy Amber – chính hãng, có bản chiết 5ml và full size 80ml.', 85000.00, NULL, 'NH-002', '["https://placehold.co/600x800?text=FA%20Spicy%20Amber"]', 'https://placehold.co/600x800?text=FA%20Spicy%20Amber', '1e76682a-1137-4d03-82bd-0ec834da6daa', '1ad5e6ef-8208-4c2f-8d42-199fd8c3ba81', false, true, 'active', '2026-05-20 02:01:00', '2026-05-20 02:01:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('a9bb2f0e-fcce-4ebc-a1f6-d766c966a796', 'YSL Y', 'ysl-y', 'YSL Y – chính hãng, có bản chiết 5ml và full size 100ml.', 190000.00, NULL, 'NH-003', '["https://placehold.co/600x800?text=YSL%20Y"]', 'https://placehold.co/600x800?text=YSL%20Y', '1e76682a-1137-4d03-82bd-0ec834da6daa', '88f0e5f9-dddb-4e5c-ad57-b2583936c0b0', true, true, 'active', '2026-05-20 02:02:00', '2026-05-20 02:02:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('a588c546-1a3d-4764-bbb6-52ae40a7d5ea', 'Armaf Suits', 'armaf-suits', 'Armaf Suits – chính hãng, có bản chiết 5ml và full size 100ml.', 95000.00, NULL, 'NH-004', '["https://placehold.co/600x800?text=Armaf%20Suits"]', 'https://placehold.co/600x800?text=Armaf%20Suits', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'fbcf50ee-e91c-40bb-99e3-b0ca743ab2f1', false, true, 'active', '2026-05-20 02:03:00', '2026-05-20 02:03:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('d5e52991-6320-4846-b2a0-acf4c6b8a656', 'Armaf Ody Aqua', 'armaf-ody-aqua', 'Armaf Ody Aqua – chính hãng, có bản chiết 5ml và full size 100ml.', 90000.00, NULL, 'NH-005', '["https://placehold.co/600x800?text=Armaf%20Ody%20Aqua"]', 'https://placehold.co/600x800?text=Armaf%20Ody%20Aqua', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'fbcf50ee-e91c-40bb-99e3-b0ca743ab2f1', false, true, 'active', '2026-05-20 02:04:00', '2026-05-20 02:04:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('26c1fbeb-b253-4edc-8a72-98958de5dd8c', 'Ralph Lauren Polo Blue', 'ralph-lauren-polo-blue', 'Ralph Lauren Polo Blue – chính hãng, có bản chiết 5ml và full size 125ml.', 160000.00, NULL, 'NH-006', '["https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue"]', 'https://placehold.co/600x800?text=Ralph%20Lauren%20Polo%20Blue', '1e76682a-1137-4d03-82bd-0ec834da6daa', '9349a1c1-f6ea-49f3-98f3-679ff1918895', false, true, 'active', '2026-05-20 02:05:00', '2026-05-20 02:05:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('3e141ef1-70ed-4487-8b3b-00ee77b958a4', 'Versace Pour Homme', 'versace-pour-homme', 'Versace Pour Homme – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-007', '["https://placehold.co/600x800?text=Versace%20Pour%20Homme"]', 'https://placehold.co/600x800?text=Versace%20Pour%20Homme', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'b1cdd2f9-7898-4403-83eb-1770d27f6ec5', false, true, 'active', '2026-05-20 02:06:00', '2026-05-20 02:06:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('bc11612d-1515-4952-bf4c-515c9b4dbcdd', 'Mont Blanc Explorer', 'mont-blanc-explorer', 'Mont Blanc Explorer – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-008', '["https://placehold.co/600x800?text=Mont%20Blanc%20Explorer"]', 'https://placehold.co/600x800?text=Mont%20Blanc%20Explorer', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'ccd745d3-f38a-46e3-9977-ae6b073238d4', false, true, 'active', '2026-05-20 02:07:00', '2026-05-20 02:07:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('0d012afb-33d6-4314-8e5e-d9a777aba5da', 'Dior Sauvage EDP', 'dior-sauvage-edp', 'Dior Sauvage EDP – chính hãng, có bản chiết 5ml và full size 100ml.', 180000.00, NULL, 'NH-009', '["https://placehold.co/600x800?text=Dior%20Sauvage%20EDP"]', 'https://placehold.co/600x800?text=Dior%20Sauvage%20EDP', '1e76682a-1137-4d03-82bd-0ec834da6daa', '47d0fdc1-894b-43b5-9f45-3e8757b5841a', false, true, 'active', '2026-05-20 02:08:00', '2026-05-20 02:08:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('fba1ebd8-aa82-4a9f-8736-8ff80d633e36', 'Chanel Bleu de Chanel EDP', 'chanel-bleu-de-chanel-edp', 'Chanel Bleu de Chanel EDP – chính hãng, có bản chiết 5ml và full size 100ml.', 200000.00, NULL, 'NH-010', '["https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP"]', 'https://placehold.co/600x800?text=Chanel%20Bleu%20de%20Chanel%20EDP', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'e9f09dcf-b845-45e2-885b-3910fc1d6c8a', false, true, 'active', '2026-05-20 02:09:00', '2026-05-20 02:09:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('74a02642-56b7-43db-ad7d-1ed7e372b415', 'Giorgio Armani Code', 'giorgio-armani-code', 'Giorgio Armani Code – chính hãng, có bản chiết 5ml và full size 100ml.', 170000.00, NULL, 'NH-011', '["https://placehold.co/600x800?text=Giorgio%20Armani%20Code"]', 'https://placehold.co/600x800?text=Giorgio%20Armani%20Code', '1e76682a-1137-4d03-82bd-0ec834da6daa', '43c3c5be-552d-4f71-baca-d94fd25f6e0e', false, true, 'active', '2026-05-20 02:10:00', '2026-05-20 02:10:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('5b321fec-cee1-46ed-be92-c3988f76c3d4', 'Dior Homme Intense', 'dior-homme-intense', 'Dior Homme Intense – chính hãng, có bản chiết 5ml và full size 100ml.', 210000.00, NULL, 'NH-012', '["https://placehold.co/600x800?text=Dior%20Homme%20Intense"]', 'https://placehold.co/600x800?text=Dior%20Homme%20Intense', '1e76682a-1137-4d03-82bd-0ec834da6daa', '47d0fdc1-894b-43b5-9f45-3e8757b5841a', false, true, 'active', '2026-05-20 02:11:00', '2026-05-20 02:11:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('7a579a1a-1158-457a-ae0b-c0cfb1f5687a', 'Tom Ford Noir Extreme', 'tom-ford-noir-extreme', 'Tom Ford Noir Extreme – chính hãng, có bản chiết 5ml và full size 100ml.', 280000.00, NULL, 'NH-013', '["https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme"]', 'https://placehold.co/600x800?text=Tom%20Ford%20Noir%20Extreme', '1e76682a-1137-4d03-82bd-0ec834da6daa', '6a60a1e3-eabd-41ca-9e38-b321c0c19a1b', false, true, 'active', '2026-05-20 02:12:00', '2026-05-20 02:12:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('e9626f5a-cc99-46d1-a134-6d3378b87143', 'Prada Luna Rossa Carbon', 'prada-luna-rossa-carbon', 'Prada Luna Rossa Carbon – chính hãng, có bản chiết 5ml và full size 100ml.', 170000.00, NULL, 'NH-014', '["https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon"]', 'https://placehold.co/600x800?text=Prada%20Luna%20Rossa%20Carbon', '1e76682a-1137-4d03-82bd-0ec834da6daa', 'e11d2b0b-6601-40d1-b367-989f45855ca9', false, true, 'active', '2026-05-20 02:13:00', '2026-05-20 02:13:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('9a32db47-c8b2-4772-8368-fded5dffd577', 'Giorgio Armani Acqua di Giò', 'giorgio-armani-acqua-di-gio', 'Giorgio Armani Acqua di Giò – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-015', '["https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2"]', 'https://placehold.co/600x800?text=Giorgio%20Armani%20Acqua%20di%20Gi%C3%B2', '1e76682a-1137-4d03-82bd-0ec834da6daa', '43c3c5be-552d-4f71-baca-d94fd25f6e0e', false, true, 'active', '2026-05-20 02:14:00', '2026-05-20 02:14:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('cc95980d-b04e-4514-95c8-54d4415f9d48', 'YSL La Nuit de L''Homme', 'ysl-la-nuit-de-l-homme', 'YSL La Nuit de L''Homme – chính hãng, có bản chiết 5ml và full size 100ml.', 160000.00, NULL, 'NH-016', '["https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme"]', 'https://placehold.co/600x800?text=YSL%20La%20Nuit%20de%20L''Homme', '1e76682a-1137-4d03-82bd-0ec834da6daa', '88f0e5f9-dddb-4e5c-ad57-b2583936c0b0', false, true, 'active', '2026-05-20 02:15:00', '2026-05-20 02:15:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('39fdb9b8-338f-47be-b0cd-2a04f8bfac00', 'Burberry Hero', 'burberry-hero', 'Burberry Hero – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-017', '["https://placehold.co/600x800?text=Burberry%20Hero"]', 'https://placehold.co/600x800?text=Burberry%20Hero', '1e76682a-1137-4d03-82bd-0ec834da6daa', '09de6d53-8fd5-43b6-8b18-d46cefea202a', false, true, 'active', '2026-05-20 02:16:00', '2026-05-20 02:16:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('c95a8250-9566-467d-8660-b686b6421d97', 'Hugo Boss Bottled', 'hugo-boss-bottled', 'Hugo Boss Bottled – chính hãng, có bản chiết 5ml và full size 100ml.', 140000.00, NULL, 'NH-018', '["https://placehold.co/600x800?text=Hugo%20Boss%20Bottled"]', 'https://placehold.co/600x800?text=Hugo%20Boss%20Bottled', '1e76682a-1137-4d03-82bd-0ec834da6daa', '04f193c5-bf5f-4d6e-a158-b54efebd60ad', false, true, 'active', '2026-05-20 02:17:00', '2026-05-20 02:17:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('0d81f84c-66b1-45e7-b7c7-895214b27064', 'Jean Paul Gaultier Le Male', 'jean-paul-gaultier-le-male', 'Jean Paul Gaultier Le Male – chính hãng, có bản chiết 5ml và full size 125ml.', 150000.00, NULL, 'NH-019', '["https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male"]', 'https://placehold.co/600x800?text=Jean%20Paul%20Gaultier%20Le%20Male', '1e76682a-1137-4d03-82bd-0ec834da6daa', '676d1e6d-d609-4568-b7bc-1e005a7af471', false, true, 'active', '2026-05-20 02:18:00', '2026-05-20 02:18:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('f1e96a61-3654-41cf-a4eb-69b038bb68de', 'Creed Aventus', 'creed-aventus', 'Creed Aventus – chính hãng, có bản chiết 5ml và full size 100ml.', 350000.00, NULL, 'NH-020', '["https://placehold.co/600x800?text=Creed%20Aventus"]', 'https://placehold.co/600x800?text=Creed%20Aventus', '1e76682a-1137-4d03-82bd-0ec834da6daa', '0beb26c0-aca9-4574-8c9a-9dfe923b05ad', false, true, 'active', '2026-05-20 02:19:00', '2026-05-20 02:19:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('56acb014-ad59-41fb-8a36-048b17ef0c4f', 'Marwa', 'marwa', 'Marwa – chính hãng, có bản chiết 5ml và full size 100ml.', 80000.00, NULL, 'NH-021', '["https://placehold.co/600x800?text=Marwa"]', 'https://placehold.co/600x800?text=Marwa', '4cbebae4-d387-4af8-9395-33410d27bce8', '55047b5d-84f7-437f-984c-fb8c7e2c7b59', false, true, 'active', '2026-05-20 02:20:00', '2026-05-20 02:20:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('c83a918e-66e7-405e-ad0c-71fbfc94da2d', 'Narciso Rodriguez Musc Noir Rose', 'narciso-rodriguez-musc-noir-rose', 'Narciso Rodriguez Musc Noir Rose – chính hãng, có bản chiết 5ml và full size 90ml.', 190000.00, NULL, 'NH-022', '["https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose"]', 'https://placehold.co/600x800?text=Narciso%20Rodriguez%20Musc%20Noir%20Rose', '4cbebae4-d387-4af8-9395-33410d27bce8', '3e4b98b8-3d3e-43ba-a838-ce0d1babe988', false, true, 'active', '2026-05-20 02:21:00', '2026-05-20 02:21:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('d9d64f98-2c79-4a60-984f-4431cf902a98', 'Calvin Klein Euphoria', 'calvin-klein-euphoria', 'Calvin Klein Euphoria – chính hãng, có bản chiết 5ml và full size 100ml.', 140000.00, NULL, 'NH-023', '["https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria"]', 'https://placehold.co/600x800?text=Calvin%20Klein%20Euphoria', '4cbebae4-d387-4af8-9395-33410d27bce8', '56cd7b8d-db8a-47a1-b748-817e02aa17cf', false, true, 'active', '2026-05-20 02:22:00', '2026-05-20 02:22:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('bfd90953-59f8-4a51-b821-217311801d43', 'Moschino Toy Girl', 'moschino-toy-girl', 'Moschino Toy Girl – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-024', '["https://placehold.co/600x800?text=Moschino%20Toy%20Girl"]', 'https://placehold.co/600x800?text=Moschino%20Toy%20Girl', '4cbebae4-d387-4af8-9395-33410d27bce8', 'f0cfadcc-7547-44fe-a8dc-dffb54fe6b47', false, true, 'active', '2026-05-20 02:23:00', '2026-05-20 02:23:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('58b02d18-eeca-48c9-8703-34470db8e23a', 'Delilah Blanc', 'delilah-blanc', 'Delilah Blanc – chính hãng, có bản chiết 5ml và full size 100ml.', 85000.00, NULL, 'NH-025', '["https://placehold.co/600x800?text=Delilah%20Blanc"]', 'https://placehold.co/600x800?text=Delilah%20Blanc', '4cbebae4-d387-4af8-9395-33410d27bce8', 'dd22d720-c0cd-4505-8f4d-2f3abcbde784', false, true, 'active', '2026-05-20 02:24:00', '2026-05-20 02:24:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('26c1c7e0-9156-40ea-84b9-4dc7f86d250a', 'Dolce & Gabbana L''Imperatrice', 'dolce-gabbana-l-imperatrice', 'Dolce & Gabbana L''Imperatrice – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-026', '["https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice"]', 'https://placehold.co/600x800?text=Dolce%20%26%20Gabbana%20L''Imperatrice', '4cbebae4-d387-4af8-9395-33410d27bce8', '041be055-89a7-4ffa-880d-e02790075750', false, true, 'active', '2026-05-20 02:25:00', '2026-05-20 02:25:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('a4f896c5-658b-45d0-9848-e695fbfb95ac', 'Mugler Alien Goddess', 'mugler-alien-goddess', 'Mugler Alien Goddess – chính hãng, có bản chiết 5ml và full size 90ml.', 180000.00, NULL, 'NH-027', '["https://placehold.co/600x800?text=Mugler%20Alien%20Goddess"]', 'https://placehold.co/600x800?text=Mugler%20Alien%20Goddess', '4cbebae4-d387-4af8-9395-33410d27bce8', '941d28db-18a8-41dd-ba88-90c99f4e5214', false, true, 'active', '2026-05-20 02:26:00', '2026-05-20 02:26:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('b4b7dfe6-8d8d-4950-933d-fb11ce8d8136', 'Chloé Nomade', 'chloe-nomade', 'Chloé Nomade – chính hãng, có bản chiết 5ml và full size 75ml.', 180000.00, NULL, 'NH-028', '["https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade"]', 'https://placehold.co/600x800?text=Chlo%C3%A9%20Nomade', '4cbebae4-d387-4af8-9395-33410d27bce8', '0fbc2cbb-b140-4741-b09d-bc8f62dec1bc', false, true, 'active', '2026-05-20 02:27:00', '2026-05-20 02:27:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('26db82f4-6d9f-4052-9105-4cf50ad1290d', 'Paco Rabanne 1 Million Lady', 'paco-rabanne-1-million-lady', 'Paco Rabanne 1 Million Lady – chính hãng, có bản chiết 5ml và full size 80ml.', 150000.00, NULL, 'NH-029', '["https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady"]', 'https://placehold.co/600x800?text=Paco%20Rabanne%201%20Million%20Lady', '4cbebae4-d387-4af8-9395-33410d27bce8', '157f841f-9e61-49ae-b9fe-56c9b64656ad', false, true, 'active', '2026-05-20 02:28:00', '2026-05-20 02:28:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('2a5ed441-95b4-45ec-9a48-904f1bf30620', 'Chanel Coco Mademoiselle', 'chanel-coco-mademoiselle', 'Chanel Coco Mademoiselle – chính hãng, có bản chiết 5ml và full size 50ml.', 210000.00, NULL, 'NH-030', '["https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle"]', 'https://placehold.co/600x800?text=Chanel%20Coco%20Mademoiselle', '4cbebae4-d387-4af8-9395-33410d27bce8', 'e9f09dcf-b845-45e2-885b-3910fc1d6c8a', false, true, 'active', '2026-05-20 02:29:00', '2026-05-20 02:29:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('e81aaad8-5c8e-47c6-9dd8-da398e2c4adb', 'Dior Miss Dior Blooming Bouquet', 'dior-miss-dior-blooming-bouquet', 'Dior Miss Dior Blooming Bouquet – chính hãng, có bản chiết 5ml và full size 100ml.', 170000.00, NULL, 'NH-031', '["https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet"]', 'https://placehold.co/600x800?text=Dior%20Miss%20Dior%20Blooming%20Bouquet', '4cbebae4-d387-4af8-9395-33410d27bce8', '47d0fdc1-894b-43b5-9f45-3e8757b5841a', false, true, 'active', '2026-05-20 02:30:00', '2026-05-20 02:30:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('6a932beb-a37d-4912-930e-c1c4af62fb8f', 'YSL Black Opium', 'ysl-black-opium', 'YSL Black Opium – chính hãng, có bản chiết 5ml và full size 90ml.', 190000.00, NULL, 'NH-032', '["https://placehold.co/600x800?text=YSL%20Black%20Opium"]', 'https://placehold.co/600x800?text=YSL%20Black%20Opium', '4cbebae4-d387-4af8-9395-33410d27bce8', '88f0e5f9-dddb-4e5c-ad57-b2583936c0b0', false, true, 'active', '2026-05-20 02:31:00', '2026-05-20 02:31:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('d43c066e-9657-4b5f-9b20-68fe20812470', 'Lancôme La Vie Est Belle', 'lancome-la-vie-est-belle', 'Lancôme La Vie Est Belle – chính hãng, có bản chiết 5ml và full size 100ml.', 160000.00, NULL, 'NH-033', '["https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle"]', 'https://placehold.co/600x800?text=Lanc%C3%B4me%20La%20Vie%20Est%20Belle', '4cbebae4-d387-4af8-9395-33410d27bce8', 'adb32944-6f6f-43fa-99cd-e9e2e66325fc', false, true, 'active', '2026-05-20 02:32:00', '2026-05-20 02:32:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('f0ec8fce-7b09-4e68-8751-246df9ec6309', 'Gucci Bloom', 'gucci-bloom', 'Gucci Bloom – chính hãng, có bản chiết 5ml và full size 100ml.', 180000.00, NULL, 'NH-034', '["https://placehold.co/600x800?text=Gucci%20Bloom"]', 'https://placehold.co/600x800?text=Gucci%20Bloom', '4cbebae4-d387-4af8-9395-33410d27bce8', '619014ec-008a-4da9-a994-685e7db1bed0', false, true, 'active', '2026-05-20 02:33:00', '2026-05-20 02:33:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('732e0bfd-751c-435a-8933-50dd2fcdca9d', 'Viktor & Rolf Flowerbomb', 'viktor-rolf-flowerbomb', 'Viktor & Rolf Flowerbomb – chính hãng, có bản chiết 5ml và full size 100ml.', 200000.00, NULL, 'NH-035', '["https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb"]', 'https://placehold.co/600x800?text=Viktor%20%26%20Rolf%20Flowerbomb', '4cbebae4-d387-4af8-9395-33410d27bce8', 'f3730ef5-d85f-493d-8f9c-f8e4377a8eb4', false, true, 'active', '2026-05-20 02:34:00', '2026-05-20 02:34:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('ec60d584-0a3c-45b7-b6a8-d69a161612a6', 'Carolina Herrera Good Girl', 'carolina-herrera-good-girl', 'Carolina Herrera Good Girl – chính hãng, có bản chiết 5ml và full size 80ml.', 190000.00, NULL, 'NH-036', '["https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl"]', 'https://placehold.co/600x800?text=Carolina%20Herrera%20Good%20Girl', '4cbebae4-d387-4af8-9395-33410d27bce8', '3af4f56a-8272-490d-ae2d-3777d17e7164', false, true, 'active', '2026-05-20 02:35:00', '2026-05-20 02:35:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('221c0656-390c-4056-a57c-59451f361ff5', 'Marc Jacobs Daisy', 'marc-jacobs-daisy', 'Marc Jacobs Daisy – chính hãng, có bản chiết 5ml và full size 100ml.', 150000.00, NULL, 'NH-037', '["https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy"]', 'https://placehold.co/600x800?text=Marc%20Jacobs%20Daisy', '4cbebae4-d387-4af8-9395-33410d27bce8', '7d8b0dc4-cac2-4b50-90aa-75fe24467353', false, true, 'active', '2026-05-20 02:36:00', '2026-05-20 02:36:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('35b243b1-1d9f-47fa-9836-99c5f6ed0c0b', 'Burberry Her', 'burberry-her', 'Burberry Her – chính hãng, có bản chiết 5ml và full size 100ml.', 160000.00, NULL, 'NH-038', '["https://placehold.co/600x800?text=Burberry%20Her"]', 'https://placehold.co/600x800?text=Burberry%20Her', '4cbebae4-d387-4af8-9395-33410d27bce8', '09de6d53-8fd5-43b6-8b18-d46cefea202a', false, true, 'active', '2026-05-20 02:37:00', '2026-05-20 02:37:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('0bcd63ed-b433-440d-b46b-bb916da36e69', 'Versace Bright Crystal', 'versace-bright-crystal', 'Versace Bright Crystal – chính hãng, có bản chiết 5ml và full size 90ml.', 140000.00, NULL, 'NH-039', '["https://placehold.co/600x800?text=Versace%20Bright%20Crystal"]', 'https://placehold.co/600x800?text=Versace%20Bright%20Crystal', '4cbebae4-d387-4af8-9395-33410d27bce8', 'b1cdd2f9-7898-4403-83eb-1770d27f6ec5', false, true, 'active', '2026-05-20 02:38:00', '2026-05-20 02:38:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('dae23ef0-b635-4ffb-8f9b-566233c123c6', 'Giorgio Armani Sì', 'giorgio-armani-si', 'Giorgio Armani Sì – chính hãng, có bản chiết 5ml và full size 100ml.', 190000.00, NULL, 'NH-040', '["https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC"]', 'https://placehold.co/600x800?text=Giorgio%20Armani%20S%C3%AC', '4cbebae4-d387-4af8-9395-33410d27bce8', '43c3c5be-552d-4f71-baca-d94fd25f6e0e', false, true, 'active', '2026-05-20 02:39:00', '2026-05-20 02:39:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('848dc0d7-b682-411c-a96e-c8567389f86c', 'Maison Asrar Majesty', 'maison-asrar-majesty', 'Maison Asrar Majesty – chính hãng, có bản chiết 5ml và full size 100ml.', 120000.00, NULL, 'NH-041', '["https://placehold.co/600x800?text=Maison%20Asrar%20Majesty"]', 'https://placehold.co/600x800?text=Maison%20Asrar%20Majesty', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'd089c678-57ea-4056-9f2c-fc7db4072aa3', false, true, 'active', '2026-05-20 02:40:00', '2026-05-20 02:40:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('83e82f4e-aa8c-4968-a84c-4f989e711d90', 'Maison Asrar Vanguard', 'maison-asrar-vanguard', 'Maison Asrar Vanguard – chính hãng, có bản chiết 5ml và full size 100ml.', 120000.00, NULL, 'NH-042', '["https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard"]', 'https://placehold.co/600x800?text=Maison%20Asrar%20Vanguard', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'd089c678-57ea-4056-9f2c-fc7db4072aa3', false, true, 'active', '2026-05-20 02:41:00', '2026-05-20 02:41:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('c66c66c0-2f28-4873-994b-b622bc6e7c3a', 'Black Paw Bu Zhi Chun', 'black-paw-bu-zhi-chun', 'Black Paw Bu Zhi Chun – chính hãng, có bản chiết 5ml và full size 100ml.', 110000.00, NULL, 'NH-043', '["https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun"]', 'https://placehold.co/600x800?text=Black%20Paw%20Bu%20Zhi%20Chun', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'e0b84466-014b-47ae-9a70-e33b5f7f15c6', false, true, 'active', '2026-05-20 02:42:00', '2026-05-20 02:42:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('113f3d73-1cb7-4e52-b6fa-cdb3c1c8c086', 'Alex Blue Oceanic', 'alex-blue-oceanic', 'Alex Blue Oceanic – chính hãng, có bản chiết 5ml và full size 100ml.', 85000.00, NULL, 'NH-044', '["https://placehold.co/600x800?text=Alex%20Blue%20Oceanic"]', 'https://placehold.co/600x800?text=Alex%20Blue%20Oceanic', 'ef5e4285-eafa-4462-b630-996e45770b2d', '8aa83ef7-2721-4ce1-bc78-e3d0f76dfb93', false, true, 'active', '2026-05-20 02:43:00', '2026-05-20 02:43:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('afa8f756-ac62-430d-9d4a-f76452001bff', 'Ventana EDP', 'ventana-edp', 'Ventana EDP – chính hãng, có bản chiết 5ml và full size 100ml.', 90000.00, NULL, 'NH-045', '["https://placehold.co/600x800?text=Ventana%20EDP"]', 'https://placehold.co/600x800?text=Ventana%20EDP', 'ef5e4285-eafa-4462-b630-996e45770b2d', '55047b5d-84f7-437f-984c-fb8c7e2c7b59', false, true, 'active', '2026-05-20 02:44:00', '2026-05-20 02:44:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('81021396-8a7b-4965-a4f2-cfbc58d8515b', 'Mandarin Sky', 'mandarin-sky', 'Mandarin Sky – chính hãng, có bản chiết 5ml và full size 100ml.', 85000.00, NULL, 'NH-046', '["https://placehold.co/600x800?text=Mandarin%20Sky"]', 'https://placehold.co/600x800?text=Mandarin%20Sky', 'ef5e4285-eafa-4462-b630-996e45770b2d', '55047b5d-84f7-437f-984c-fb8c7e2c7b59', false, true, 'active', '2026-05-20 02:45:00', '2026-05-20 02:45:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('2ee10323-1559-43ff-a91d-a58dc7469330', 'SL Cedra', 'sl-cedra', 'SL Cedra – chính hãng, có bản chiết 5ml và full size 100ml.', 90000.00, NULL, 'NH-047', '["https://placehold.co/600x800?text=SL%20Cedra"]', 'https://placehold.co/600x800?text=SL%20Cedra', 'ef5e4285-eafa-4462-b630-996e45770b2d', '55047b5d-84f7-437f-984c-fb8c7e2c7b59', false, true, 'active', '2026-05-20 02:46:00', '2026-05-20 02:46:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('c846524a-de53-4d68-96c7-d198ae09ce36', 'Clean Reserve Suede Oud', 'clean-reserve-suede-oud', 'Clean Reserve Suede Oud – chính hãng, có bản chiết 5ml và full size 100ml.', 220000.00, NULL, 'NH-048', '["https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud"]', 'https://placehold.co/600x800?text=Clean%20Reserve%20Suede%20Oud', 'ef5e4285-eafa-4462-b630-996e45770b2d', '2c64e9a6-6225-4a41-bb09-8ef29797faf0', false, true, 'active', '2026-05-20 02:47:00', '2026-05-20 02:47:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('f8d7b3dd-110a-4bc1-ad90-af6bd843bad7', 'Replica Autumn Vibes', 'replica-autumn-vibes', 'Replica Autumn Vibes – chính hãng, có bản chiết 5ml và full size 100ml.', 230000.00, NULL, 'NH-049', '["https://placehold.co/600x800?text=Replica%20Autumn%20Vibes"]', 'https://placehold.co/600x800?text=Replica%20Autumn%20Vibes', 'ef5e4285-eafa-4462-b630-996e45770b2d', '01e5f51c-a058-40f5-a065-4d3d6733eda2', false, true, 'active', '2026-05-20 02:48:00', '2026-05-20 02:48:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('4aec5f21-e3fb-4152-958e-782545d2a8f6', 'Mancera Cedrat Boise', 'mancera-cedrat-boise', 'Mancera Cedrat Boise – chính hãng, có bản chiết 5ml và full size 120ml.', 260000.00, NULL, 'NH-050', '["https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise"]', 'https://placehold.co/600x800?text=Mancera%20Cedrat%20Boise', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'd40416b6-165d-41fe-afd2-0d331ad75f7b', false, true, 'active', '2026-05-20 02:49:00', '2026-05-20 02:49:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('ab9e1fa3-f2db-4a40-9987-27b9b10f70d0', 'Maison Francis Kurkdjian Baccarat Rouge 540', 'maison-francis-kurkdjian-baccarat-rouge-540', 'Maison Francis Kurkdjian Baccarat Rouge 540 – chính hãng, có bản chiết 5ml và full size 70ml.', 420000.00, NULL, 'NH-051', '["https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540"]', 'https://placehold.co/600x800?text=Maison%20Francis%20Kurkdjian%20Baccarat%20Rouge%20540', 'ef5e4285-eafa-4462-b630-996e45770b2d', '2cab8744-baae-496a-a0dd-cf5ceec67d43', false, true, 'active', '2026-05-20 02:50:00', '2026-05-20 02:50:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'Le Labo Santal 33', 'le-labo-santal-33', 'Le Labo Santal 33 – chính hãng, có bản chiết 5ml và full size 50ml.', 350000.00, NULL, 'NH-052', '["https://placehold.co/600x800?text=Le%20Labo%20Santal%2033"]', 'https://placehold.co/600x800?text=Le%20Labo%20Santal%2033', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'de4607f6-860b-4c2e-a48e-132e1ad83651', false, true, 'active', '2026-05-20 02:51:00', '2026-05-20 02:51:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('90dd33e5-cce3-4294-b3ac-13c703d2fb5f', 'Tom Ford Oud Wood', 'tom-ford-oud-wood', 'Tom Ford Oud Wood – chính hãng, có bản chiết 5ml và full size 50ml.', 320000.00, NULL, 'NH-053', '["https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood"]', 'https://placehold.co/600x800?text=Tom%20Ford%20Oud%20Wood', 'ef5e4285-eafa-4462-b630-996e45770b2d', '6a60a1e3-eabd-41ca-9e38-b321c0c19a1b', false, true, 'active', '2026-05-20 02:52:00', '2026-05-20 02:52:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('f851d448-b28d-49b0-a685-9c4c0bd562c2', 'Jo Malone Wood Sage & Sea Salt', 'jo-malone-wood-sage-sea-salt', 'Jo Malone Wood Sage & Sea Salt – chính hãng, có bản chiết 5ml và full size 100ml.', 230000.00, NULL, 'NH-054', '["https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt"]', 'https://placehold.co/600x800?text=Jo%20Malone%20Wood%20Sage%20%26%20Sea%20Salt', 'ef5e4285-eafa-4462-b630-996e45770b2d', '8ce21af9-86c5-40cd-a8ae-f980e96b3b2d', false, true, 'active', '2026-05-20 02:53:00', '2026-05-20 02:53:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('d7bc6d2e-6dc0-48a8-80ca-b23731656bc2', 'Byredo Gypsy Water', 'byredo-gypsy-water', 'Byredo Gypsy Water – chính hãng, có bản chiết 5ml và full size 100ml.', 290000.00, NULL, 'NH-055', '["https://placehold.co/600x800?text=Byredo%20Gypsy%20Water"]', 'https://placehold.co/600x800?text=Byredo%20Gypsy%20Water', 'ef5e4285-eafa-4462-b630-996e45770b2d', '2148c28e-adba-433e-8729-46c66981ab26', false, true, 'active', '2026-05-20 02:54:00', '2026-05-20 02:54:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('a851abaa-c890-45d8-b090-98bb493b9b7c', 'Initio Side Effect', 'initio-side-effect', 'Initio Side Effect – chính hãng, có bản chiết 5ml và full size 90ml.', 340000.00, NULL, 'NH-056', '["https://placehold.co/600x800?text=Initio%20Side%20Effect"]', 'https://placehold.co/600x800?text=Initio%20Side%20Effect', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'b0635099-6ae7-40a2-97b1-938a46740fb9', false, true, 'active', '2026-05-20 02:55:00', '2026-05-20 02:55:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('6debe505-16b4-4327-b348-86bba322d83f', 'Kilian Black Phantom', 'kilian-black-phantom', 'Kilian Black Phantom – chính hãng, có bản chiết 5ml và full size 50ml.', 330000.00, NULL, 'NH-057', '["https://placehold.co/600x800?text=Kilian%20Black%20Phantom"]', 'https://placehold.co/600x800?text=Kilian%20Black%20Phantom', 'ef5e4285-eafa-4462-b630-996e45770b2d', '665423d4-b695-485f-99d6-965ea00e10d4', false, true, 'active', '2026-05-20 02:56:00', '2026-05-20 02:56:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('0bd35d17-aac3-44c7-a7b7-87eaed156fd1', 'Amouage Interlude', 'amouage-interlude', 'Amouage Interlude – chính hãng, có bản chiết 5ml và full size 100ml.', 350000.00, NULL, 'NH-058', '["https://placehold.co/600x800?text=Amouage%20Interlude"]', 'https://placehold.co/600x800?text=Amouage%20Interlude', 'ef5e4285-eafa-4462-b630-996e45770b2d', '9b92db69-f939-41fc-935d-dba17e16629a', false, true, 'active', '2026-05-20 02:57:00', '2026-05-20 02:57:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('8f206d54-f1e1-47c7-8b95-00b9c8685c23', 'Xerjoff Naxos', 'xerjoff-naxos', 'Xerjoff Naxos – chính hãng, có bản chiết 5ml và full size 100ml.', 360000.00, NULL, 'NH-059', '["https://placehold.co/600x800?text=Xerjoff%20Naxos"]', 'https://placehold.co/600x800?text=Xerjoff%20Naxos', 'ef5e4285-eafa-4462-b630-996e45770b2d', 'be8d8f86-e88f-4313-b911-d9fdc18c1d7d', false, true, 'active', '2026-05-20 02:58:00', '2026-05-20 02:58:00');
INSERT INTO public.products (id, name, slug, description, price, compare_price, sku, images, thumbnail_url, category_id, brand_id, is_featured, is_active, status, created_at, updated_at) VALUES ('d0d8d0af-2b48-42fe-ade2-59f3eb5f25ec', 'Parfums de Marly Layton', 'parfums-de-marly-layton', 'Parfums de Marly Layton – chính hãng, có bản chiết 5ml và full size 125ml.', 300000.00, NULL, 'NH-060', '["https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton"]', 'https://placehold.co/600x800?text=Parfums%20de%20Marly%20Layton', 'ef5e4285-eafa-4462-b630-996e45770b2d', '641949e2-7875-4609-9062-d36215a01d88', false, true, 'active', '2026-05-20 02:59:00', '2026-05-20 02:59:00');


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.refresh_tokens (id, user_id, token_hash, expires_at, revoked_at, created_at) VALUES ('e5ab5da8-3608-4f9a-b18f-b8617efe85ba', '7843e9d6-af83-41ec-95e7-34bfa80452e6', '17a3f4cb816006a783c9a04efc89e56c631d1b00b1e0adc4710356bf1504bd67', '2026-10-01 01:00:00', NULL, '2026-09-01 01:00:00');
INSERT INTO public.refresh_tokens (id, user_id, token_hash, expires_at, revoked_at, created_at) VALUES ('00f539df-0cc4-4f7f-a195-4ecee8e31ef0', 'dc217c62-cb06-4741-a0ac-9159277b42bb', 'd84d5744900e48f546ddac344adcd1e68ef8269f545e562c1725ed08369da0ca', '2026-10-01 01:00:00', '2026-09-01 10:30:00', '2026-09-01 01:00:00');


--
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('58e943df-0871-464a-a91a-c151154f6f88', '0d012afb-33d6-4314-8e5e-d9a777aba5da', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 5, 'Mùi nam tính, lưu hương hơn 8 tiếng.', 'approved', '2026-06-12 12:00:00');
INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('64adb823-0743-4867-a63e-186bb8d189d0', '2a5ed441-95b4-45ec-9a48-904f1bf30620', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 5, 'Hàng chính hãng, đóng gói cẩn thận.', 'approved', '2026-06-25 01:20:00');
INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('6a7b222b-24f8-4c35-b338-ed70f8e0435e', '3e141ef1-70ed-4487-8b3b-00ee77b958a4', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 4, 'Thơm mát, hợp đi làm. Toả hương vừa phải.', 'approved', '2026-07-10 14:10:00');
INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('716a7954-7d5d-4b84-813f-c35404aad6ca', 'b1d68c46-2f8d-4ea5-af28-934ed34ee8c6', 'a6737b94-7d08-4641-881a-0da358aeaf19', 4, 'Mùi gỗ đàn hương rất riêng.', 'approved', '2026-08-01 05:00:00');
INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('d4843a46-918c-458c-bccc-0ae06251eecb', '0d012afb-33d6-4314-8e5e-d9a777aba5da', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 4, 'Dùng buổi tối rất ổn.', 'approved', '2026-10-02 11:45:00');
INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('d2863fb4-4da7-4136-9e98-2a2ba28f878f', '56acb014-ad59-41fb-8a36-048b17ef0c4f', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 3, 'Hương hơi ngọt so với mong đợi.', 'pending', '2026-11-03 02:15:00');
INSERT INTO public.reviews (id, product_id, user_id, rating, comment, status, created_at) VALUES ('e836d9f6-a1bd-419c-b4d2-51174e2360f5', 'a588c546-1a3d-4764-bbb6-52ae40a7d5ea', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 1, 'Nội dung quảng cáo trang khác (ví dụ bị từ chối).', 'rejected', '2026-10-20 16:05:00');


--
-- Data for Name: settings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.settings (id, key, value, updated_at) VALUES ('83ecea29-7190-4627-aaf9-eabdc4657a5e', 'store_name', 'Perfume Store', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('a166a581-292a-4be9-89d8-046dfb718682', 'store_email', 'hotro@perfume.test', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('158d2d15-7ca8-4397-91ae-16ded31a5d30', 'store_phone', '0900000000', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('deefffb9-400b-4f90-a4b2-a2090d8dfcd1', 'store_address', '1 Đường Mẫu, Quận Cầu Giấy, Hà Nội', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('a976c698-50f3-4ecf-b165-480354966df3', 'payment_cod_enabled', 'true', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('9c7dfd23-a36a-4940-b4c7-66c18098bfff', 'payment_bank_enabled', 'true', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('291979a4-cda9-47b8-a9c9-368adb1235ca', 'payment_vnpay_enabled', 'true', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('db2db1b0-d504-4b5c-a482-43f48261de4f', 'payment_momo_enabled', 'true', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('6669a5d4-8cac-4459-98d1-37e5eb116128', 'shipping_fee', '30000', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('2bdfaaf1-287e-46fb-95b7-b923ceb197fb', 'free_shipping_threshold', '2000000', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('b9f7f054-116b-4757-9228-645e7111535c', 'seo_title', 'Perfume Store - Nước hoa chính hãng', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('b3389cdf-7269-40dd-97b8-1977cec3ca9e', 'seo_description', 'Nước hoa chính hãng và bản chiết 5ml.', '2026-05-20 02:00:00');
INSERT INTO public.settings (id, key, value, updated_at) VALUES ('77a9bb11-4040-45a9-a201-39ecd227b3b9', 'seo_keywords', 'nước hoa, nước hoa chiết', '2026-05-20 02:00:00');


--
-- Data for Name: staff_roles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.staff_roles (id, name, description, permissions, created_at, updated_at) VALUES ('0355c5c6-c34a-45c4-84a2-d1c4f29185b3', 'Thu ngân', 'Duyệt đơn, xem hoá đơn và quản lý thanh toán', '["dashboard.view","orders.view","orders.approve","invoices.view","payments.manage"]', '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.staff_roles (id, name, description, permissions, created_at, updated_at) VALUES ('007433e1-c85c-4e61-804b-68e8a943b744', 'Quản lý hàng hoá', 'Quản lý sản phẩm, danh mục và tồn kho', '["products.manage","catalog.manage","inventory.manage"]', '2026-05-20 02:00:00', '2026-05-20 02:00:00');


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.suppliers (id, name, contact_name, phone, email, address, note, is_active, created_at, updated_at) VALUES ('3812ec09-9faa-410d-990b-d86242acd738', 'Công ty Phân phối Hương Việt (demo)', 'Nguyễn Văn A', '0900000101', 'ncc-a@example.test', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.suppliers (id, name, contact_name, phone, email, address, note, is_active, created_at, updated_at) VALUES ('5bc75e8a-e676-4b46-824a-bc2bd677dd43', 'Nhà nhập khẩu Mùi Hương (demo)', 'Trần Thị B', '0900000102', 'ncc-b@example.test', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');
INSERT INTO public.suppliers (id, name, contact_name, phone, email, address, note, is_active, created_at, updated_at) VALUES ('df5afee4-d5b2-436d-b26f-c6c1576e503a', 'Tổng kho Nước hoa Miền Nam (demo)', 'Lê Văn C', '0900000103', 'ncc-c@example.test', NULL, NULL, true, '2026-05-20 02:00:00', '2026-05-20 02:00:00');


--
-- Data for Name: user_addresses; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.user_addresses (id, user_id, label, full_name, phone, province, district, ward, street, is_default, created_at, updated_at) VALUES ('c90a5f6c-7f92-406d-b5ce-9fc0d2386c2c', '7843e9d6-af83-41ec-95e7-34bfa80452e6', 'Nhà riêng', 'Khách Hàng Một', '0900000011', 'Hà Nội', 'Quận Cầu Giấy', 'Phường Dịch Vọng', '12 Đường Mẫu', true, '2026-06-01 03:00:00', '2026-06-01 03:00:00');
INSERT INTO public.user_addresses (id, user_id, label, full_name, phone, province, district, ward, street, is_default, created_at, updated_at) VALUES ('fe0953d7-7352-4bfd-95e5-878a01c9fc38', 'b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'Nhà riêng', 'Khách Hàng Hai', '0900000012', 'TP. Hồ Chí Minh', 'Quận 1', 'Phường Bến Nghé', '34 Đường Thử Nghiệm', true, '2026-06-01 03:00:00', '2026-06-01 03:00:00');
INSERT INTO public.user_addresses (id, user_id, label, full_name, phone, province, district, ward, street, is_default, created_at, updated_at) VALUES ('03b0630d-07b1-48cf-95c4-274ab1d1ba30', '0c24962d-94f3-4d03-b6af-fd04f31080f4', 'Nhà riêng', 'Khách Hàng Ba', '0900000013', 'Đà Nẵng', 'Quận Hải Châu', 'Phường Hải Châu 1', '56 Đường Minh Hoạ', true, '2026-06-01 03:00:00', '2026-06-01 03:00:00');
INSERT INTO public.user_addresses (id, user_id, label, full_name, phone, province, district, ward, street, is_default, created_at, updated_at) VALUES ('34d185ea-5e9f-4267-9b87-f684c1a67174', 'a6737b94-7d08-4641-881a-0da358aeaf19', 'Nhà riêng', 'Khách Hàng Bốn', '0900000014', 'Cần Thơ', 'Quận Ninh Kiều', 'Phường Tân An', '78 Đường Ví Dụ', true, '2026-06-01 03:00:00', '2026-06-01 03:00:00');


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('df3359b3-2983-4a07-b202-b19307025eab', 'admin@perfume.test', '$2b$10$PerfumeStoreDemoSalt.uZdDmvqumNb.dQoZl2h7PozyOz6r5L1.', 'Quản trị viên', '0900000001', NULL, 'admin', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', NULL);
INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('dc217c62-cb06-4741-a0ac-9159277b42bb', 'nhanvien1@perfume.test', '$2b$10$PerfumeStoreDemoSalt.uAJwCjDVeFtpLEasqlPrMjl9OvAzYMRi', 'Nhân viên Bán hàng 1', '0900000002', NULL, 'staff', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', NULL);
INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('4ea04e55-9faf-4459-8ca9-334bd9e77d1a', 'nhanvien2@perfume.test', '$2b$10$PerfumeStoreDemoSalt.uAJwCjDVeFtpLEasqlPrMjl9OvAzYMRi', 'Nhân viên Bán hàng 2', '0900000003', NULL, 'staff', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', '0355c5c6-c34a-45c4-84a2-d1c4f29185b3');
INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('7843e9d6-af83-41ec-95e7-34bfa80452e6', 'khach1@perfume.test', '$2b$10$PerfumeStoreDemoSalt.u8oODF14u.0LsFGndI4tobYmT5JVzClm', 'Khách Hàng Một', '0900000011', NULL, 'customer', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', NULL);
INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('b87b9b02-3f2a-4b15-85e1-5e97d9bf98bc', 'khach2@perfume.test', '$2b$10$PerfumeStoreDemoSalt.u8oODF14u.0LsFGndI4tobYmT5JVzClm', 'Khách Hàng Hai', '0900000012', NULL, 'customer', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', NULL);
INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('0c24962d-94f3-4d03-b6af-fd04f31080f4', 'khach3@perfume.test', '$2b$10$PerfumeStoreDemoSalt.u8oODF14u.0LsFGndI4tobYmT5JVzClm', 'Khách Hàng Ba', '0900000013', NULL, 'customer', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', NULL);
INSERT INTO public.users (id, email, password, full_name, phone, avatar, role, is_active, created_at, updated_at, staff_role_id) VALUES ('a6737b94-7d08-4641-881a-0da358aeaf19', 'khach4@perfume.test', '$2b$10$PerfumeStoreDemoSalt.u8oODF14u.0LsFGndI4tobYmT5JVzClm', 'Khách Hàng Bốn', '0900000014', NULL, 'customer', true, '2026-05-20 02:00:00', '2026-05-20 02:00:00', NULL);


--
-- Data for Name: variant_option_values; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('69953598-5233-4cad-8be1-9048c3171274', 'f1285350-67c4-45e9-884d-dc18c27e7504', '1d866217-f341-4e06-a7fa-dbab905dd4a5');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('98caad6c-d78c-48db-9503-ed6555411d6f', '49aaa45d-1477-4686-8635-e9a19a7d4fe6', 'c442130c-a8d9-4899-89ac-023422ad0cc0');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('7e7b24d8-f521-47a9-afe1-c51fc16de5a7', '070bfb26-3db6-458f-8c98-7c5d3fb220a4', '2fc419cf-e079-4ed9-b385-2f484aaf91b6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('2b206805-68ff-46d5-bb89-c4c640dc447e', 'bd2680e7-1c82-44a4-a05f-c21dd806d144', '6aad807e-b200-49e3-87ff-b9d69c19f66a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('2e576d5d-fa87-4b64-913c-b9c6aed117da', 'c0d3c5fe-2007-49af-8573-d88c9a86d842', 'acafb582-8d6f-4cc7-be36-4693c0a87ea3');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('a7707ca9-c548-496e-b63c-e0e7e5eabbbc', '420c3b4d-65b1-4309-88f3-09e597a97cc2', 'c5e5bcf0-9c14-4dcd-95d1-44ddd8960fe3');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('6da93697-511e-4b13-b768-c95ec97dd82d', 'ae400ed7-63da-433c-afba-ac9f84a756b6', '125e7f21-23cd-4255-a986-35f462485d08');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('9b36a831-3731-463c-86ae-630d5d30a089', '642e36a9-792d-46d4-8b37-4027d1186d95', '596eb87a-0c46-4950-8bd4-b84aa2fa1cac');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('4acbfe3f-f5f0-4600-a954-98bcbfaed139', '4052ede9-95d2-41ce-abc8-035f253b558c', 'f0285cc3-6088-495e-8829-647864778c53');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('f859e50d-ee45-4912-9cd7-fc59d9a0bed5', 'bac3302a-f4a2-4ca3-bb16-d822dadeee03', '5cdd6b59-afc5-46b6-a892-d8d0db377ccb');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8827ea74-4884-422a-a9b1-b484ea6d5fd4', 'ba688922-1055-4eee-bec0-63c0db91b0eb', '3dfbac51-eb89-4794-83fc-8006a64751a5');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('e8de1228-d38a-4ae8-9a2c-6daee19451fe', 'e864ec66-bc7d-4ba5-a20b-67461cd4b5e9', 'df1abf39-0b74-4d3c-bc0b-2799d68f21bd');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('dbefdf09-7d0f-4d2b-935d-8062fd39447f', '3d8c855a-75b5-495e-b3fc-990169a40928', 'd248d7b0-f641-4b30-8062-525ea7aeee35');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('df958ed1-130e-414b-a1be-571cb745f91e', '718d42f3-2d7d-412d-a3c3-80dca0fd26b7', '564795b4-2d75-45cd-9a6c-4c9c0fd4bb9b');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('c1d2c814-8db0-412b-9647-b5ae66205182', 'a0158f25-74dc-4dd2-b03e-2cfda9e7d527', '908e4a39-6d80-416a-ae37-c866939b04b0');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('ca815e25-6008-4e8f-b6ef-70d175f8ff7d', 'e8a84fed-58c8-4bac-9b7d-53f16ba302df', 'c6feef91-bc48-48e4-9567-0408c89a7d7b');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('d22dcd35-326c-4019-9f80-7e3666e0acef', '48161625-7520-414e-88f5-76904fd43bf1', 'ad2cae9d-2f6e-4c0a-8044-75f0bdd27853');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('6c97ee60-00a1-4360-96a7-b150cf70db6b', 'e7502d99-03fb-4a74-bc71-5318bd55badf', '12054298-c7b8-479b-be20-b87dee86efa9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8bb39ed0-b60d-4cfa-8519-d3561d6d918b', '1a9edbee-a89c-4463-a93d-32512968073a', '094cc08e-d21d-4adf-a7e6-00e62bf13f22');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('369d9e2d-c4af-4000-99a7-c3657f3b36f1', '73798df9-fc8d-4b86-a082-2c3c56588d07', '805a45ac-2e01-4f4f-829a-8c88d2ad371c');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b2bf1085-0ba1-432b-a760-cbaa05bbb994', '750a1a95-08fe-41bf-934d-514efeafbf8b', 'c5e097e8-9293-4d1b-96c0-91c3868d0578');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('defcc2a8-2606-43b3-8eef-5c43a7afa30c', '52cd5c61-76da-4f44-af94-ca763340c98b', 'f38c7b3f-c7d8-416d-a3d1-50e3e57c3e48');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8250c023-fcf9-4278-941e-c5b75b342938', '7b3b50de-32c9-4456-b206-39328acecf56', '46538d63-e4af-4164-a289-219c41456c55');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('f022cbff-11d5-4715-b8bf-7c6b537140f2', '4a45bdee-9e27-495f-a58e-56db4aa15c79', 'a0b823b0-bec1-44d4-a548-ecd7a1585ad0');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('d18e3c91-8795-4492-b30d-989bb3805373', 'a07f9932-7305-485d-8d43-82b1b198275b', '8db6a3d3-10ef-4b77-bb81-a53ae757ab62');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('aebdc174-ff07-48b5-8728-ac581ec74bee', '136496f9-2e83-4aeb-8f8b-327d4426d7fa', 'c843f1f6-77d9-4afe-b94a-30466259fcef');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('cc843b63-9830-45bc-a56f-7ea7e33ccf8a', '2606219b-9976-48b9-b49e-29b92c667f24', 'c847e646-062a-4983-bb50-27f7815a1b08');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('3c42f458-12ed-42dd-bd3a-4069371edeb3', 'ea7ca8bc-4283-4aac-8bac-ab4aaf06f279', '660cafc0-a682-4ddd-b5bf-a432e85c95f2');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b18ba99d-c1f5-4286-b9ca-501145040d70', 'ce5a2335-54ef-4536-9177-888325e6f9b7', '0a1d8282-f745-4ed9-ba1a-3cecbfb7715e');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('508ed5d3-614f-4e5b-b50b-41b2e3386aa2', '45022b18-9eff-4ce9-80dc-62f79a83559b', 'ece6947c-c3a6-483d-9ae4-162fc9b7b7c5');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('342f07ec-4c50-4c6e-b07f-cb5b82dc31e5', 'b3d26471-6192-4cbb-b4e8-078b40813a6e', '8a4abf5e-b068-4fb3-9c06-ee2e1fc656f9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('4b29c6e5-cf91-43bd-847f-5c89f6364eae', '4a6a4366-182a-4de4-acf1-3dee5891a3ee', '4d1c94ad-9751-451e-a1c9-fbe6f27e4c00');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('7931b6d8-eb34-4b10-b40f-e1372d0f532a', '3a105e14-cf3f-4500-9e90-f2ed987ec8c1', 'a4dc94e5-996a-4a73-b728-ffa57440ec5c');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('882fd4f8-3f78-436f-90f8-66e1278cbf19', '60122ec7-cc81-48d5-a901-69955b074b53', '99ccbfa2-5539-4835-a785-fb4b462ee300');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('ba23dbc0-892a-4202-94b8-68fbd8b5b7ce', '6edb212e-3124-44b9-9a54-13a07ef2db9a', '82ec44e0-91a0-41e7-830f-333e10385baa');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('83166221-4145-4a1f-ae60-577051297930', '2d52c7f0-bec6-4b48-b939-2e75055cff47', '6352c5f6-2893-49bf-adff-d4e830026311');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('d2b17e93-d4ab-4f5f-8742-3448528fe856', '2e7ed84d-5c64-4dc5-a335-015b5c6ff1ec', '0c46b98c-e268-4fb4-b6c2-c1176995acbe');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8aa30cc9-ce21-4e4d-9d93-83d3282c3944', '7b61de4c-7b69-42c2-9124-f9ddeb42bc94', 'cf0e297d-d371-4d18-93f0-831d7abdeba6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('0de04b77-bacb-4154-a2b0-ce3827d8b0e8', 'c05f6cce-30db-4a85-a49e-aff70fae8e11', '3fbd73a3-1a1d-4948-a3c2-85bb8f7d1dec');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('af158706-97da-4671-9efd-3747f2cb9e32', '64c68c15-0915-4b2b-ad9d-f5909c8be3d2', '60c443e4-82d8-4574-a8c0-f85b3e2578b4');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('6c312262-eae2-42b2-a2c7-50bbd97b6a7a', '62ed5c04-2295-4f8e-a304-e1492b032a2c', '5f4bb848-7dc4-4c73-a40c-67d4e814fc27');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('74e9ccc1-f17d-40af-9cad-b1add8a4e547', '6ebcfb96-4f86-40a9-b763-59d92672cd6c', '014fdd94-5167-41ab-a1e1-3b1c061ebf4a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('84c3d967-fd04-4dba-9382-d8b91db62d02', '13ba3275-1b6f-4f70-9cf0-dcca6292a2f5', '3becf0f9-47f6-4ad4-92ed-642bede99352');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('6ae90413-b05d-4990-84d2-d0c11a5d36d9', 'e1c18f00-94cd-48d3-9628-6ebef61f0f3b', 'fd149ed3-b9dc-4354-8c77-84d60dc403c6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('0267abf3-bc61-4f7c-855a-a59d5a0e16ee', '89da76ab-2448-4f38-a7cc-1111c11b291b', '3e02d633-d7f3-4b88-962c-d50e12848451');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('2fefc91c-dd07-4b78-9b32-50a42eef8ca0', 'f23c01d2-8850-4a9c-b310-cf1f574ecf82', 'afa7a9f8-546c-4321-aeea-2a3cfa48f8bb');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('337c45f1-9c2e-4309-b2b3-b5ddac22d2d9', '3155317f-c323-4c7c-98ec-2bab7d763dc8', '12d8c21b-c4fd-40f4-8755-6d110d7fbc83');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('feb45dd8-8ca9-42e5-ab30-28b32ac8dc68', 'caff7445-d661-4d25-9524-6dce0ef04262', 'f520d320-9b1f-4094-b9dd-b86ace06bd82');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('84bb2b67-0c97-4ad6-8a53-3c8376ced372', '8435b4a3-2ee8-487f-b926-f9767054a1e9', 'eb128b42-4b07-4db6-910b-b80f047d851e');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('a6e76656-f980-45a0-ab62-1f29e059ad45', '4748e6b3-9a3f-4e29-8c55-7763bea0fa44', '57caf7b7-56c8-4e74-9c93-67fa8bcad8f1');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('e6448243-c572-4a51-b6db-b0730432f138', 'b1f4b22f-1d2f-4310-856d-d23ce90b5c3a', 'aa449df2-ae03-4c84-acfd-5f681684928a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8bc5eeea-e4db-4c45-8a52-6715669c98c9', 'a994168b-c4e0-4ed6-a7d4-722cb97026d0', 'eba9ebdb-3129-45c0-aa28-b8496689700b');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('3b7b9ebf-c928-47f9-b727-b799c7c5de56', '29720e18-8466-488a-9f7d-fea4268af6a5', '7c387dc3-58d0-4639-a795-63393291698c');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('c9f65499-c31f-4d52-a959-5d9863c3ac3d', '726f9b14-6436-4e86-98ba-0c3f6f0449ba', '3a372caa-4ed1-49e7-96af-1daebdd96ae6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('ecc8df17-af15-453f-95da-fe95c33bc149', '0c7081f9-1815-4b76-8e5b-729534f634d3', '1cd58770-c669-41d0-8c1e-348230c921c8');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('7dea3125-87e4-459d-9f84-5ae6c3dbfb9a', '1a4203eb-5aeb-4381-977d-b540ca019c02', '2868fd76-73fb-4655-bd21-3aacd91c12f9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('51bad733-8533-4fee-b384-cf385095150f', '4b531288-bbdd-4d56-be98-616cac264c40', '82d1540a-f8a5-47a0-8526-7e861302e681');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('1743db06-cee1-4cd0-9515-981785ed96ef', '0f6ff087-402b-46a9-9d8a-1a5fe238a288', '840df83f-90f1-4835-b636-7c74ba0791aa');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('2f032ff5-235a-45a3-9dc8-47c34c7670f6', '59721f18-175f-49d7-b514-49b41a7b3074', '379def61-600b-42ac-b958-e34c328ba742');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b5b33273-5dc3-444e-ac9c-238ac24196e6', '9a7a3dd4-c4f0-41e7-8d3f-f8dd2e086927', '1ac92658-787f-4222-95a2-c54d3f02d677');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('557078a1-94d4-4116-b122-0538685f1ce2', '63844ce2-cf26-4052-84ed-815b3ec45bd6', 'cf636cf7-69cb-4b60-8bdd-cf282c907133');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('c20d5a83-1a35-4342-a90a-489aaa255caa', 'f83a15c2-a3ba-4de6-83ef-6c90e5ba0304', '60f292c4-7963-4389-97bf-e60a31a24d63');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('3acb0722-9874-41e8-b635-b59330e4ac1c', '94be689d-ef5d-4496-a01f-725495939233', '272afb3f-8455-49f1-9b76-0d876c22bc7a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('955efb92-986c-4bcb-9f0a-b07b499f334a', '6f30aa4c-2428-47cd-aa97-95ef24eda252', '29b43a7f-77ca-4ef6-b417-4c6bb51b1a18');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('c3063ef7-d44c-4fa9-8fe6-d9939834096b', '0432f31a-95c8-41f6-8dc2-1c13c8448a17', 'af9b2e1a-98c5-4b84-b6c7-29c7af40762a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('421f7ad2-66b6-4124-8d85-6f07d99b833b', '5bba52fc-a108-4a46-b608-8a32592f4a33', '113b8182-6cc5-4399-b6e8-f41209e3d7a5');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('60b9d6c7-eb75-40b2-9062-151a1422d846', 'a7d1e750-d328-4e76-8ff4-5101586658c1', '0fb7c762-71da-4b89-bfa4-17972f78a835');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('a9b50f4c-5540-439a-a0de-dacc8b598ff7', 'aa65575d-cdde-4bad-99c6-7f948396f9d4', '43c9fa0a-77af-453f-9150-b2a522a2f750');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8fa51737-373e-470c-afba-bc26093e2b2f', '5bfcbc85-54db-4941-94a1-a9d39fa22046', '765e473e-b82d-47ce-8fad-00f3b9fbc4a9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('9f9f5b24-4256-40c2-a0d4-d2bf20989ed3', '02b7f857-95be-4724-8d7e-5fde22c79e11', '25f68f7a-7ad4-47b3-91a9-1f6ea8bf4647');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('63b39614-72d6-45c6-9270-60b11bceb97b', '167a39f3-6d8e-496b-8a40-95939f5f647d', 'c9c2cc55-8e5d-4587-85e0-6940b7cae925');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('0aec74b2-c93a-4ac3-b93e-fe0e2ac2c888', '1c7db1ca-1174-4e45-be6b-4f0265f5651e', 'c5a0c1ab-8f00-4d5e-8ef3-711bae2c65f6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('9344a244-785b-4a57-8419-d60802978e5f', '6ffaa546-4ae7-4b14-ad28-833b6c75e9ab', '834ca138-6dde-4ede-b72f-da43c8166f87');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('e7ce3f91-458b-4522-a3ed-367b9ed7be72', '3fa9c4c5-02ee-426b-8807-e36c06bd96c5', '57ab285b-433e-4ddf-83cd-701a258e2687');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('931a6cd5-5281-419e-a586-e2497a48bf78', 'e98bc244-a93f-4318-9f61-cad8b93f88f2', '8fcda993-dd86-4b66-ae0b-187cea3dd05b');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('7a2461db-460d-4f8d-bf50-a5ad854b9e1f', '84a60c25-b0b6-40e6-accf-63c9047dee8f', 'a6eda281-e8eb-4e82-bec5-fc8bbc29fb69');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b9d40b46-1611-46f8-936a-0c73eea4d7a8', '1ea753c0-a3b1-4ab0-8c1a-bc0e87261bd9', 'ba11b0a7-d770-411b-910c-f48643cc66b9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('62bc004d-a4ac-47ad-bd2e-10b2c3adafb9', '538a7dce-df24-4852-98c3-bad7f2ba8d0a', '8610d602-072a-4a94-a4d7-446c1c0166b9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('e4ef95c0-1628-494e-950d-97d25f5dadf6', 'c7e76010-9736-4e22-a657-54028521affd', '9097e991-cd8a-4cc8-a604-52c7c71570e9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('70ca7ac2-c946-461d-86a7-6cc4f8687147', '7813f99a-d4bb-46d4-809e-bdee041d5066', '867ebc47-1f47-4663-b281-48c7aa1c717f');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('f716d23c-5fa6-418d-bc8c-78344f2f52da', '28dd552d-56f4-4635-8005-500c497ffe94', '894d0550-ed76-43f8-bf1b-361107350463');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('65da20c4-f71d-4415-a537-f09729baaed7', '46a80e2a-3e2f-4bdc-a95c-0ed2c47cb0b5', '1703b8cd-f7eb-45e2-838d-4df27af1f2e8');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('27f4f41b-7be6-4e82-a57d-b197b1ea7987', 'df014722-3d8b-4535-90d6-f8606c492660', '89a3f87c-f5b8-41a6-a18a-7272b1a292f2');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('51c0b0a3-b7e5-4ce8-8426-96af3a4ae494', '98304261-658f-4be0-b31e-dec0f542a182', '17cbbbfc-66da-40f4-a5f9-0c956b968baf');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('62fc2187-ec0a-4805-b7c0-9551a5d8dee9', 'a1cbdd2c-8543-4e1c-9f21-d2bd42ced89e', '770f7d9c-d2ac-4d03-b6c3-025734a96789');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('ab2aab78-6ac9-42d8-a0d0-4db629a8d056', 'd483570a-7b09-41cd-8db5-d87c87b0498f', 'd548fb02-b776-46a5-8ac1-83e954d97250');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('3bce4789-27c5-45c5-b76e-f04490433cc4', '1d41457a-a808-4c09-9d23-91372205f132', '73453601-0795-4ce1-9f24-d767a7da3330');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('683dfe96-380d-46fd-884b-91aaa1d110f1', 'c0806f71-9e18-4b07-9c7b-203a7af13b8b', 'de84a40f-2212-4864-94c3-243997f171f0');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('ead732d4-9ce6-4dba-b174-598930f7de9a', 'c5ad42c0-d646-4b4d-b3d3-d28eeda673b6', '376250a6-dda3-47e0-b1a9-b30d3cbf3b43');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('bbe68907-5f79-4f07-bcfb-1e7d697049ec', '53ba95f2-412f-464c-9a4c-aa5cd10b02bc', '32621ca3-4903-455f-bd90-c83eb4f1923c');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('8f7fcd3b-733c-4d0b-a734-6a71c00f6e18', 'd2759ee7-26df-4c2f-920a-653ecec787e7', '4d825276-b106-4e60-a46d-ff47f421b4d7');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('3005e992-0cbb-4219-bfe2-3ba74f347523', '87b58475-dd42-42ac-bc83-2f29cdb75eba', '48ddad00-cf94-4665-bd14-741843fe28ef');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('805dfc79-2734-4e76-9194-82ba59a2f623', '61ab22d5-f4f1-49df-be46-c93ae3fcc610', 'e2dd6862-fc27-497b-9adc-062c729832c6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('21e7f196-aa32-426e-9ab4-16bb95c777bc', '0b332934-2094-49ec-99b4-e15c1522b08d', '518c15cd-353c-46d7-8e7d-632ecd7e65c7');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('78d6f757-a187-4b3f-a204-beeccfe272c9', '6eb054e4-da49-41c6-97be-3c81634b8e0e', '092018cc-5945-4012-88c1-c0f35978268a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('c7dd260b-aa99-4bf1-963f-da05c463c60a', '88f591cd-31bd-4094-ac91-88961efea613', '29c94131-bd39-405c-ae18-2d4fad9e38f5');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('a2b97530-44fe-4420-99be-fefa028b17bc', '826c56eb-c404-4454-bc4d-2045049ce352', '4acdfc5f-7744-46c2-8b57-c66955d48c70');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('7d8f82d4-2b38-4036-b8df-4aad65115580', 'ee0dd5f8-e63e-4f70-a1a9-d9c03182ecd2', '8fca1f13-e141-43bc-b55d-6b73c74cdc7f');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('27630025-2ec1-4424-993d-2729cd2c8a79', '16fc8f1a-7ccf-48a1-8357-3819c44549a4', '65658874-197f-4de9-b9d1-9bc042086921');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b187bfcc-92e4-41bd-b3d5-315c878cec35', '98c1190b-fecf-40c4-b791-a43035f7fbac', 'fe64f00c-0b97-40dd-9cf0-963f2fd42c0c');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('d26ffc99-b4e9-49fe-a791-ba40447bc4f7', '5b865f11-e753-4255-9ecc-07e2c75d34e0', '11c75995-386d-43e7-994f-2e8d56e2a9b1');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('1543d9e6-7cbf-4fb8-83eb-a7b7c3a8ddf2', 'ac17dfa5-3999-4d7d-bf5d-ee186d1ba345', '2249959e-48d5-46c4-b821-59eda0db123e');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('a54569d6-9c66-48f5-8589-886278c56d2d', '70c4fec0-a59d-4a46-b5a8-9a9299b2f15a', '6009665e-7bf0-4c43-beaa-03a20523c5c9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('69580739-e9d5-4802-86f8-2f8fcd57c2c6', 'a30f2f48-62be-4476-a635-b814d145ca9b', '182943c3-f0a3-4a0b-b7a0-41a688e21603');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('0fb7db61-7e72-44ce-871c-40e809e169e5', 'c202e494-b34f-4113-9520-c3276beac3b4', '3f642767-08d5-4cdc-8b6d-441d3c998a59');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('782a3c57-1c1d-49b2-ad7e-f48b9f05d698', '65642367-30d4-468d-9968-08b9e078f003', '8d5fd894-8d0e-44e9-a361-06a77793e60a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('eab7e98a-02e7-4725-beb1-75ee3d3ed9eb', '9f0edae9-9dab-4400-babd-a02009c0ecc6', '33e37c49-e37a-4beb-9f64-87e6db6ea817');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('10c5be09-cdf1-4b27-8be2-9aa760fd7119', 'ba8fe3c2-c0c1-4510-9e01-f025a6473614', 'c9bf2a29-5373-45b5-b62e-c3eff22b8af9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b2fcb256-9c5b-4fae-981a-e070f19446c9', 'b714f5be-eeee-4574-8522-789a781aef48', '24061b89-075a-4055-b06f-0100345ef44a');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('fe599d1f-e374-4645-8ad6-681aa7af55d2', '4c9f6c90-3b20-4923-bd97-b5f186f277b5', '937d51f1-be9b-4986-b2f2-5f41d6ec9cc2');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('384455e3-198d-4119-a749-324e6875fd79', '197d6f0a-1951-428d-b0c0-ad329fb11b11', '748fdbf0-f8ba-4bc9-b3a8-0d200f4fd2b0');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('642d66b9-0b09-4bce-9af1-8a2f991b6917', '090fda3b-81d0-46db-bb76-0a1d849e7ca5', '190179e6-ddde-4580-94a6-e788b86da8f6');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('4f64ecae-0f78-4ec0-a4ba-a27695429c36', '5f41bb46-c8b4-47be-b8f2-2a32fd3da750', '2b8f0155-4e8e-4404-a2af-612db0970cec');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('e7b7d0a3-52a5-4607-b970-f3caceee814f', '840e24e8-9175-45ce-ae77-c1e740d076d4', '7296ac0e-6871-4a50-96e7-621b47a296c0');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('04040358-46ca-4763-baf7-12b8ff2ebf94', 'b0232984-11bc-4382-a327-b06038efd048', 'ccfc7eae-5a67-477d-a277-eafe5b89b0ad');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('78955cc2-6537-4130-aa6a-a93b9b2d18a3', 'def96785-312a-421c-8043-c260fd8cdb54', 'b3330c47-3cf8-4322-b39b-0ad1524a3406');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('b07e0ca9-a9dc-406b-9d59-ed699695f6ef', '9ee3b023-2849-4679-b121-cc904d13f6b5', '8a3907e5-ec93-4a35-a33a-dcb106666830');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('ff2f41c2-fcaf-4db8-9008-53b9ced89e2f', '72588af2-465c-41fa-a002-50cfbfd38f89', '5b91bd42-c002-47ea-a235-cc2572114da9');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('d43b12a1-6313-4246-9fed-294fddf96eaa', '8959b4dc-0c94-454c-8a51-3b669a8a7af1', '6a7635f9-8429-4346-9114-04936eb8ef1b');
INSERT INTO public.variant_option_values (id, variant_id, option_value_id) VALUES ('6fc5973b-bd2d-41c3-80a7-1b40fd82d22e', 'ac6619af-49ed-4766-a02e-b687f0cef739', '79c06adf-2cdc-4c8c-9a77-07a2b360e816');


--
-- Data for Name: vouchers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.vouchers (id, code, description, type, value, min_order_amount, max_discount, usage_limit, used_count, starts_at, expires_at, is_active, created_at) VALUES ('38cb0c12-a48c-4c22-8ed4-77695d1c8667', 'SAVE10', 'Giảm 10% cho đơn từ 500.000 ₫, tối đa 100.000 ₫', 'percentage', 10.00, 500000.00, 100000.00, 100, 2, '2026-05-31 17:00:00', '2027-12-31 16:59:00', true, '2026-05-20 02:00:00');
INSERT INTO public.vouchers (id, code, description, type, value, min_order_amount, max_discount, usage_limit, used_count, starts_at, expires_at, is_active, created_at) VALUES ('90d84ee4-bae6-4925-8b3e-1bb214dd14b9', 'GIAM50K', 'Giảm 50.000 ₫ cho đơn từ 1.000.000 ₫', 'fixed', 50000.00, 1000000.00, NULL, 50, 1, '2026-07-31 17:00:00', '2027-12-31 16:59:00', true, '2026-05-20 02:00:00');
INSERT INTO public.vouchers (id, code, description, type, value, min_order_amount, max_discount, usage_limit, used_count, starts_at, expires_at, is_active, created_at) VALUES ('65b8d4e2-f52c-4dd5-9acd-ed64dc82982a', 'HE2026', 'Khuyến mãi hè 2026 (đã hết hạn)', 'percentage', 15.00, 800000.00, 200000.00, 20, 0, '2026-05-31 17:00:00', '2026-08-31 16:59:00', false, '2026-05-20 02:00:00');


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE SET; Schema: drizzle; Owner: -
--

SELECT pg_catalog.setval('drizzle.__drizzle_migrations_id_seq', 4, true);


--
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- Name: brands brands_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_pkey PRIMARY KEY (id);


--
-- Name: brands brands_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_slug_unique UNIQUE (slug);


--
-- Name: cart_items cart_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_pkey PRIMARY KEY (id);


--
-- Name: carts carts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_pkey PRIMARY KEY (id);


--
-- Name: carts carts_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_user_id_unique UNIQUE (user_id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: categories categories_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_slug_unique UNIQUE (slug);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: inventories inventories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventories
    ADD CONSTRAINT inventories_pkey PRIMARY KEY (variant_id);


--
-- Name: inventory_receipts inventory_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_receipts
    ADD CONSTRAINT inventory_receipts_pkey PRIMARY KEY (id);


--
-- Name: invoices invoices_invoice_number_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_invoice_number_unique UNIQUE (invoice_number);


--
-- Name: invoices invoices_order_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_order_id_unique UNIQUE (order_id);


--
-- Name: invoices invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: order_status_history order_status_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_history
    ADD CONSTRAINT order_status_history_pkey PRIMARY KEY (id);


--
-- Name: orders orders_order_number_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_unique UNIQUE (order_number);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: payment_history payment_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_history
    ADD CONSTRAINT payment_history_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: product_images product_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_images
    ADD CONSTRAINT product_images_pkey PRIMARY KEY (id);


--
-- Name: product_option_values product_option_values_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_option_values
    ADD CONSTRAINT product_option_values_pkey PRIMARY KEY (id);


--
-- Name: product_options product_options_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_options
    ADD CONSTRAINT product_options_pkey PRIMARY KEY (id);


--
-- Name: product_variants product_variants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_sku_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_sku_unique UNIQUE (sku);


--
-- Name: products products_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_slug_unique UNIQUE (slug);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: settings settings_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_key_unique UNIQUE (key);


--
-- Name: settings settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_pkey PRIMARY KEY (id);


--
-- Name: staff_roles staff_roles_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_name_unique UNIQUE (name);


--
-- Name: staff_roles staff_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.staff_roles
    ADD CONSTRAINT staff_roles_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_name_unique UNIQUE (name);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: user_addresses user_addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT user_addresses_pkey PRIMARY KEY (id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: variant_option_values variant_option_values_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.variant_option_values
    ADD CONSTRAINT variant_option_values_pkey PRIMARY KEY (id);


--
-- Name: vouchers vouchers_code_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vouchers
    ADD CONSTRAINT vouchers_code_unique UNIQUE (code);


--
-- Name: vouchers vouchers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vouchers
    ADD CONSTRAINT vouchers_pkey PRIMARY KEY (id);


--
-- Name: inventory_receipts_variant; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX inventory_receipts_variant ON public.inventory_receipts USING btree (variant_id);


--
-- Name: product_variants_sku; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX product_variants_sku ON public.product_variants USING btree (sku);


--
-- Name: variant_option_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX variant_option_unique ON public.variant_option_values USING btree (variant_id, option_value_id);


--
-- Name: cart_items cart_items_cart_id_carts_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_cart_id_carts_id_fk FOREIGN KEY (cart_id) REFERENCES public.carts(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_variant_id_product_variants_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE CASCADE;


--
-- Name: carts carts_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carts
    ADD CONSTRAINT carts_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: categories categories_parent_id_categories_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_id_categories_id_fk FOREIGN KEY (parent_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: chat_messages chat_messages_conversation_id_conversations_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_conversation_id_conversations_id_fk FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) ON DELETE CASCADE;


--
-- Name: chat_messages chat_messages_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE SET NULL;


--
-- Name: conversations conversations_assigned_staff_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_assigned_staff_id_users_id_fk FOREIGN KEY (assigned_staff_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: conversations conversations_customer_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_customer_id_users_id_fk FOREIGN KEY (customer_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: inventories inventories_supplier_id_suppliers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventories
    ADD CONSTRAINT inventories_supplier_id_suppliers_id_fk FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id) ON DELETE RESTRICT;


--
-- Name: inventories inventories_variant_id_product_variants_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventories
    ADD CONSTRAINT inventories_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE CASCADE;


--
-- Name: inventory_receipts inventory_receipts_created_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_receipts
    ADD CONSTRAINT inventory_receipts_created_by_users_id_fk FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: inventory_receipts inventory_receipts_supplier_id_suppliers_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_receipts
    ADD CONSTRAINT inventory_receipts_supplier_id_suppliers_id_fk FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id) ON DELETE RESTRICT;


--
-- Name: inventory_receipts inventory_receipts_variant_id_product_variants_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventory_receipts
    ADD CONSTRAINT inventory_receipts_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE CASCADE;


--
-- Name: invoices invoices_customer_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_customer_id_users_id_fk FOREIGN KEY (customer_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: invoices invoices_issued_by_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_issued_by_users_id_fk FOREIGN KEY (issued_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: invoices invoices_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.invoices
    ADD CONSTRAINT invoices_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE RESTRICT;


--
-- Name: notifications notifications_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: order_items order_items_variant_id_product_variants_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE SET NULL;


--
-- Name: order_status_history order_status_history_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_status_history
    ADD CONSTRAINT order_status_history_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: orders orders_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: payment_history payment_history_payment_id_payments_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payment_history
    ADD CONSTRAINT payment_history_payment_id_payments_id_fk FOREIGN KEY (payment_id) REFERENCES public.payments(id) ON DELETE CASCADE;


--
-- Name: payments payments_order_id_orders_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_orders_id_fk FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE RESTRICT;


--
-- Name: product_images product_images_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_images
    ADD CONSTRAINT product_images_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_images product_images_variant_id_product_variants_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_images
    ADD CONSTRAINT product_images_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE CASCADE;


--
-- Name: product_option_values product_option_values_option_id_product_options_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_option_values
    ADD CONSTRAINT product_option_values_option_id_product_options_id_fk FOREIGN KEY (option_id) REFERENCES public.product_options(id) ON DELETE CASCADE;


--
-- Name: product_options product_options_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_options
    ADD CONSTRAINT product_options_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_variants product_variants_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: products products_brand_id_brands_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_brand_id_brands_id_fk FOREIGN KEY (brand_id) REFERENCES public.brands(id) ON DELETE SET NULL;


--
-- Name: products products_category_id_categories_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_categories_id_fk FOREIGN KEY (category_id) REFERENCES public.categories(id) ON DELETE SET NULL;


--
-- Name: refresh_tokens refresh_tokens_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_product_id_products_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_product_id_products_id_fk FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: reviews reviews_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE RESTRICT;


--
-- Name: user_addresses user_addresses_user_id_users_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_addresses
    ADD CONSTRAINT user_addresses_user_id_users_id_fk FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: users users_staff_role_id_staff_roles_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_staff_role_id_staff_roles_id_fk FOREIGN KEY (staff_role_id) REFERENCES public.staff_roles(id) ON DELETE RESTRICT;


--
-- Name: variant_option_values variant_option_values_option_value_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.variant_option_values
    ADD CONSTRAINT variant_option_values_option_value_id_fk FOREIGN KEY (option_value_id) REFERENCES public.product_option_values(id) ON DELETE CASCADE;


--
-- Name: variant_option_values variant_option_values_variant_id_product_variants_id_fk; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.variant_option_values
    ADD CONSTRAINT variant_option_values_variant_id_product_variants_id_fk FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

COMMIT;
