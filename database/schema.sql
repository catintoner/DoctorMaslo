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
    sort_order integer NOT NULL DEFAULT 0,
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

-- ==========================================
-- 4. НАЧАЛЬНОЕ НАПОЛНЕНИЕ
-- ==========================================

-- 1. Единицы измерения
INSERT INTO units (name, short_name) VALUES
    ('литр', 'л'),
    ('миллилитр', 'мл'),
    ('килограмм', 'кг'),
    ('грамм', 'г'),
    ('штука', 'шт');

-- 2. Страны и бренды
INSERT INTO countries (name) VALUES ('Россия'), ('Германия'), ('Южная Корея');

INSERT INTO brands (name, country_id) VALUES
    ('Grass', (SELECT id FROM countries WHERE name = 'Россия')),
    ('Liqui Moly', (SELECT id FROM countries WHERE name = 'Германия')),
    ('ZIC', (SELECT id FROM countries WHERE name = 'Южная Корея'));

-- 3. Категории и подкатегории
INSERT INTO categories (name, sort_order) VALUES
    ('Масла и смазки', 1),
    ('Автохимия', 2);

INSERT INTO categories (parent_id, name, sort_order) VALUES
    ((SELECT id FROM categories WHERE name = 'Масла и смазки'), 'Моторные масла', 1),
    ((SELECT id FROM categories WHERE name = 'Масла и смазки'), 'Трансмиссионные масла', 2),
    ((SELECT id FROM categories WHERE name = 'Автохимия'), 'Автошампуни', 1);

-- 4. Автошампунь (1 модель -> 2 фасовки: 1 л и 5 л)
WITH model_foam AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        (SELECT id FROM categories WHERE name = 'Автошампуни'),
        (SELECT id FROM brands WHERE name = 'Grass'),
        'Grass Active Foam Pink',
        'Концентрированное средство для бесконтактной мойки легкового и грузового транспорта.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    (
        (SELECT id FROM model_foam),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Шампунь Grass Active Foam Pink, 1 л',
        'GR-110356-1',
        '110356',
        1.000,
        450.00,
        NULL,
        25,
        'https://avito.ru'
    ),
    (
        (SELECT id FROM model_foam),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Шампунь Grass Active Foam Pink, 5 л',
        'GR-110356-5',
        '110357',
        5.000,
        1490.00,
        1650.00,
        10,
        'https://avito.ru'
    );

-- 5. Моторное масло №1 (1 модель -> 3 фасовки: 1 л, 4 л, 5 л)
WITH model_lm_motor AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        (SELECT id FROM categories WHERE name = 'Моторные масла'),
        (SELECT id FROM brands WHERE name = 'Liqui Moly'),
        'Liqui Moly Molygen New Generation 5W-40',
        'НС-синтетическое моторное масло с фирменным антифрикционным пакетом присадок Molecular Friction Control.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    (
        (SELECT id FROM model_lm_motor),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Моторное масло Liqui Moly Molygen New Generation 5W-40, 1 л',
        'LM-9053',
        '9053',
        1.000,
        1850.00,
        NULL,
        18,
        'https://avito.ru'
    ),
    (
        (SELECT id FROM model_lm_motor),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Моторное масло Liqui Moly Molygen New Generation 5W-40, 4 л',
        'LM-9054',
        '9054',
        4.000,
        6290.00,
        6900.00,
        12,
        'https://avito.ru'
    ),
    (
        (SELECT id FROM model_lm_motor),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Моторное масло Liqui Moly Molygen New Generation 5W-40, 5 л',
        'LM-9055',
        '9055',
        5.000,
        7600.00,
        NULL,
        6,
        'https://avito.ru'
    );

-- 6. Моторное масло №2 (ZIC X9 5W-30, 4 л)
WITH model_zic_motor AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        (SELECT id FROM categories WHERE name = 'Моторные масла'),
        (SELECT id FROM brands WHERE name = 'ZIC'),
        'ZIC X9 5W-30',
        'Полностью синтетическое моторное масло для бензиновых и дизельных двигателей легковых автомобилей.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    (
        (SELECT id FROM model_zic_motor),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Моторное масло ZIC X9 5W-30, 4 л',
        'ZIC-162613',
        '162613',
        4.000,
        3450.00,
        3800.00,
        15,
        'https://avito.ru'
    );

-- 7. Трансмиссионное масло №1 (Liqui Moly Top Tec ATF 1200, 1 л)
WITH model_lm_trans AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        (SELECT id FROM categories WHERE name = 'Трансмиссионные масла'),
        (SELECT id FROM brands WHERE name = 'Liqui Moly'),
        'Liqui Moly Top Tec ATF 1200',
        'НС-синтетическое трансмиссионное масло для автоматических коробок передач и ГУР.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    (
        (SELECT id FROM model_lm_trans),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Трансмиссионное масло Liqui Moly Top Tec ATF 1200, 1 л',
        'LM-3681',
        '3681',
        1.000,
        1790.00,
        NULL,
        20,
        'https://avito.ru'
    );

-- 8. Трансмиссионное масло №2 (ZIC GFT 75W-90, 4 л)
WITH model_zic_trans AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        (SELECT id FROM categories WHERE name = 'Трансмиссионные масла'),
        (SELECT id FROM brands WHERE name = 'ZIC'),
        'ZIC GFT 75W-90',
        'Синтетическое трансмиссионное масло для механических коробок передач и ведущих мостов (API GL-4/GL-5).'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    (
        (SELECT id FROM model_zic_trans),
        (SELECT id FROM units WHERE short_name = 'л'),
        'Трансмиссионное масло ZIC GFT 75W-90, 4 л',
        'ZIC-162629',
        '162629',
        4.000,
        3690.00,
        NULL,
        8,
        'https://avito.ru'
    );
