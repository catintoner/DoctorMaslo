CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ==========================================
-- 1. СПРАВОЧНИКИ
-- ==========================================

CREATE TABLE IF NOT EXISTS units (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    name character varying(50) NOT NULL,
    short_name character varying(10) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT units_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS countries (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    name character varying(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT countries_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS brands (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    country_id uuid REFERENCES countries(id) ON DELETE RESTRICT,
    name character varying(150) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT brands_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS categories (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    parent_id uuid REFERENCES categories(id) ON DELETE SET NULL,
    name character varying(150) NOT NULL,
    description text,
    image_url character varying(250),
    sort_order integer NOT NULL DEFAULT 0,
    show_on_main boolean NOT NULL DEFAULT false,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT categories_pkey PRIMARY KEY (id)
);

-- ==========================================
-- 2. КАТАЛОГ ТОВАРОВ
-- ==========================================

CREATE TABLE IF NOT EXISTS product_models (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    category_id uuid REFERENCES categories(id) ON DELETE RESTRICT,
    brand_id uuid REFERENCES brands(id) ON DELETE RESTRICT,
    name character varying(250) NOT NULL,
    description text,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT product_models_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS products (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    model_id uuid NOT NULL REFERENCES product_models(id) ON DELETE CASCADE,
    unit_id uuid NOT NULL REFERENCES units(id) ON DELETE RESTRICT,
    name character varying(250) NOT NULL,
    sku character varying(25) NOT NULL UNIQUE,
    vendor_code character varying(50),
    volume_value numeric(10,3),
    base_price numeric(12,2) NOT NULL,
    old_price numeric(12,2),
    stock_quantity integer NOT NULL DEFAULT 0,
    avito_url character varying(250),
    is_active boolean NOT NULL DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT products_pkey PRIMARY KEY (id)
);

CREATE TABLE IF NOT EXISTS product_images (
    id uuid NOT NULL DEFAULT gen_random_uuid(),
    product_id uuid NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    picture_url character varying(250) NOT NULL,
    is_main boolean NOT NULL DEFAULT false,
    sort_order integer NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT product_images_pkey PRIMARY KEY (id)
);

-- ==========================================
-- 3. ИНДЕКСЫ И ТРИГГЕРЫ
-- ==========================================

CREATE INDEX IF NOT EXISTS idx_products_model_id ON products(model_id);
CREATE INDEX IF NOT EXISTS idx_products_vendor_code ON products(vendor_code);
CREATE INDEX IF NOT EXISTS idx_product_models_category_id ON product_models(category_id);
CREATE INDEX IF NOT EXISTS idx_product_models_brand_id ON product_models(brand_id);
CREATE INDEX IF NOT EXISTS idx_categories_parent_id ON categories(parent_id);

CREATE TRIGGER trg_units_updated_at BEFORE UPDATE ON units FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_countries_updated_at BEFORE UPDATE ON countries FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_brands_updated_at BEFORE UPDATE ON brands FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_categories_updated_at BEFORE UPDATE ON categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_product_models_updated_at BEFORE UPDATE ON product_models FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_products_updated_at BEFORE UPDATE ON products FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER trg_product_images_updated_at BEFORE UPDATE ON product_images FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
