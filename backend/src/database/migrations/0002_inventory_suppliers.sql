CREATE TABLE "inventories" (
	"variant_id" varchar(36) PRIMARY KEY NOT NULL,
	"supplier_id" varchar(36),
	"quantity" integer DEFAULT 0 NOT NULL,
	"purchase_price" numeric(12, 2),
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "inventories_quantity_check" CHECK ("inventories"."quantity" >= 0)
);
--> statement-breakpoint
CREATE TABLE "inventory_receipts" (
	"id" varchar(36) PRIMARY KEY NOT NULL,
	"variant_id" varchar(36) NOT NULL,
	"supplier_id" varchar(36) NOT NULL,
	"quantity" integer NOT NULL,
	"purchase_price" numeric(12, 2) NOT NULL,
	"note" text,
	"created_by" varchar(36),
	"created_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "inventory_receipts_quantity_check" CHECK ("inventory_receipts"."quantity" > 0)
);
--> statement-breakpoint
CREATE TABLE "suppliers" (
	"id" varchar(36) PRIMARY KEY NOT NULL,
	"name" varchar(255) NOT NULL,
	"contact_name" varchar(150),
	"phone" varchar(30),
	"email" varchar(255),
	"address" text,
	"note" text,
	"is_active" boolean DEFAULT true NOT NULL,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL,
	CONSTRAINT "suppliers_name_unique" UNIQUE("name")
);
--> statement-breakpoint
ALTER TABLE "product_variants" ADD COLUMN "price_mode" varchar(10) DEFAULT 'manual' NOT NULL;--> statement-breakpoint
ALTER TABLE "product_variants" ADD COLUMN "markup_percent" numeric(7, 2);--> statement-breakpoint
ALTER TABLE "inventories" ADD CONSTRAINT "inventories_variant_id_product_variants_id_fk" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "inventories" ADD CONSTRAINT "inventories_supplier_id_suppliers_id_fk" FOREIGN KEY ("supplier_id") REFERENCES "public"."suppliers"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "inventory_receipts" ADD CONSTRAINT "inventory_receipts_variant_id_product_variants_id_fk" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "inventory_receipts" ADD CONSTRAINT "inventory_receipts_supplier_id_suppliers_id_fk" FOREIGN KEY ("supplier_id") REFERENCES "public"."suppliers"("id") ON DELETE restrict ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "inventory_receipts" ADD CONSTRAINT "inventory_receipts_created_by_users_id_fk" FOREIGN KEY ("created_by") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "inventory_receipts_variant" ON "inventory_receipts" USING btree ("variant_id");
--> statement-breakpoint
-- Chuyển số tồn đang có vào kho (chưa có giá mua cho tới lần nhập đầu tiên)
INSERT INTO "inventories" ("variant_id", "quantity")
SELECT "id", GREATEST("stock", 0) FROM "product_variants";
