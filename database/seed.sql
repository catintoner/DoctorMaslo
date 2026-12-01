-- ==========================================
-- 1. ЕДИНИЦЫ ИЗМЕРЕНИЯ (ФИКСИРОВАННЫЕ UUID)
-- ==========================================
INSERT INTO units (id, name, short_name) VALUES
    ('10000000-0000-0000-0000-000000000001', 'литр', 'л'),
    ('10000000-0000-0000-0000-000000000002', 'миллилитр', 'мл'),
    ('10000000-0000-0000-0000-000000000003', 'килограмм', 'кг'),
    ('10000000-0000-0000-0000-000000000004', 'грамм', 'г'),
    ('10000000-0000-0000-0000-000000000005', 'штука', 'шт')
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    short_name = EXCLUDED.short_name;

-- ==========================================
-- 2. БАЗОВЫЕ КАТЕГОРИИ ДЛЯ ГЛАВНОЙ СТРАНИЦЫ
-- ==========================================
INSERT INTO categories (id, parent_id, name, description, image_url, sort_order, show_on_main) VALUES
    (
        '00000000-0000-0000-0000-000000000001',
        NULL,
        'Трансмиссионные масла',
        'Большой выбор трансмиссионных масел на Ваш автомобиль',
        '/images/categories/card__transmission.jpg',
        10,
        true
    ),
    (
        '00000000-0000-0000-0000-000000000002',
        NULL,
        'Моторные масла',
        'Огромный выбор моторных масел в наличии или доставкой от 1 дня',
        '/images/categories/card__motors.jpg',
        20,
        true
    ),
    (
        '00000000-0000-0000-0000-000000000003',
        NULL,
        'Запчасти',
        'Заказ автозапчастей по каталогам',
        '/images/categories/card__details.jpg',
        30,
        true
    ),
    (
        '00000000-0000-0000-0000-000000000004',
        NULL,
        'Фильтры',
        'Воздушные, салонные, масляные, бензиновые на любой автомобиль',
        '/images/categories/card__filters.jpg',
        40,
        true
    ),
    (
        '00000000-0000-0000-0000-000000000005',
        NULL,
        'Смазки',
        'Смазки и присадки от ведущих фирм-производителей',
        '/images/categories/card__lubricants.jpg',
        50,
        true
    ),
    (
        '00000000-0000-0000-0000-000000000006',
        NULL,
        'Аксессуары и инструменты',
        'Автоаксессуары, наборы инструментов, туристическое оборудование',
        '/images/categories/card__acsess.png',
        60,
        true
    ),
    -- Дополнительная категория для автохимии (не выводится в 6 главных плиток, но доступна в каталоге)
    (
        '00000000-0000-0000-0000-000000000007',
        NULL,
        'Автохимия',
        'Профессиональная и любительская автохимия для ухода за автомобилем',
        NULL,
        70,
        false
    ),
    (
        '00000000-0000-0000-0000-000000000008',
        '00000000-0000-0000-0000-000000000007',
        'Автошампуни',
        NULL,
        NULL,
        10,
        false
    )
ON CONFLICT (id) DO UPDATE SET
    parent_id = EXCLUDED.parent_id,
    name = EXCLUDED.name,
    description = EXCLUDED.description,
    image_url = EXCLUDED.image_url,
    sort_order = EXCLUDED.sort_order,
    show_on_main = EXCLUDED.show_on_main;

-- ==========================================
-- 3. СТРАНЫ И БРЕНДЫ
-- ==========================================
INSERT INTO countries (name) VALUES ('Россия'), ('Германия'), ('Южная Корея')
ON CONFLICT (name) DO NOTHING;

INSERT INTO brands (name, country_id) VALUES
    ('Grass', (SELECT id FROM countries WHERE name = 'Россия')),
    ('Liqui Moly', (SELECT id FROM countries WHERE name = 'Германия')),
    ('ZIC', (SELECT id FROM countries WHERE name = 'Южная Корея'))
ON CONFLICT (name) DO NOTHING;

-- ==========================================
-- 4. ТЕСТОВЫЕ ТОВАРЫ (ДЛЯ ОТЛАДКИ КАТАЛОГА)
-- ==========================================

-- Автошампунь Grass (1 модель -> 2 фасовки: 1 л и 5 л)
WITH model_foam AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        '00000000-0000-0000-0000-000000000008',
        (SELECT id FROM brands WHERE name = 'Grass'),
        'Grass Active Foam Pink',
        'Концентрированное средство для бесконтактной мойки легкового и грузового транспорта.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    ((SELECT id FROM model_foam), '10000000-0000-0000-0000-000000000001', 'Шампунь Grass Active Foam Pink, 1 л', 'GR-110356-1', '110356', 1.000, 450.00, NULL, 25, 'https://avito.ru'),
    ((SELECT id FROM model_foam), '10000000-0000-0000-0000-000000000001', 'Шампунь Grass Active Foam Pink, 5 л', 'GR-110356-5', '110357', 5.000, 1490.00, 1650.00, 10, 'https://avito.ru')
ON CONFLICT (sku) DO NOTHING;

-- Моторное масло Liqui Moly (1 модель -> 3 фасовки: 1 л, 4 л, 5 л)
WITH model_lm_motor AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        '00000000-0000-0000-0000-000000000002',
        (SELECT id FROM brands WHERE name = 'Liqui Moly'),
        'Liqui Moly Molygen New Generation 5W-40',
        'НС-синтетическое моторное масло с антифрикционным пакетом присадок Molecular Friction Control.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    ((SELECT id FROM model_lm_motor), '10000000-0000-0000-0000-000000000001', 'Моторное масло Liqui Moly Molygen New Generation 5W-40, 1 л', 'LM-9053', '9053', 1.000, 1850.00, NULL, 18, 'https://avito.ru'),
    ((SELECT id FROM model_lm_motor), '10000000-0000-0000-0000-000000000001', 'Моторное масло Liqui Moly Molygen New Generation 5W-40, 4 л', 'LM-9054', '9054', 4.000, 6290.00, 6900.00, 12, 'https://avito.ru'),
    ((SELECT id FROM model_lm_motor), '10000000-0000-0000-0000-000000000001', 'Моторное масло Liqui Moly Molygen New Generation 5W-40, 5 л', 'LM-9055', '9055', 5.000, 7600.00, NULL, 6, 'https://avito.ru')
ON CONFLICT (sku) DO NOTHING;

-- Моторное масло ZIC (1 фасовка: 4 л)
WITH model_zic_motor AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        '00000000-0000-0000-0000-000000000002',
        (SELECT id FROM brands WHERE name = 'ZIC'),
        'ZIC X9 5W-30',
        'Полностью синтетическое моторное масло для бензиновых и дизельных двигателей легковых автомобилей.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    ((SELECT id FROM model_zic_motor), '10000000-0000-0000-0000-000000000001', 'Моторное масло ZIC X9 5W-30, 4 л', 'ZIC-162613', '162613', 4.000, 3450.00, 3800.00, 15, 'https://avito.ru')
ON CONFLICT (sku) DO NOTHING;

-- Трансмиссионное масло Liqui Moly (1 л)
WITH model_lm_trans AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        '00000000-0000-0000-0000-000000000001',
        (SELECT id FROM brands WHERE name = 'Liqui Moly'),
        'Liqui Moly Top Tec ATF 1200',
        'НС-синтетическое трансмиссионное масло для автоматических коробок передач и ГУР.'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    ((SELECT id FROM model_lm_trans), '10000000-0000-0000-0000-000000000001', 'Трансмиссионное масло Liqui Moly Top Tec ATF 1200, 1 л', 'LM-3681', '3681', 1.000, 1790.00, NULL, 20, 'https://avito.ru')
ON CONFLICT (sku) DO NOTHING;

-- Трансмиссионное масло ZIC (4 л)
WITH model_zic_trans AS (
    INSERT INTO product_models (category_id, brand_id, name, description)
    VALUES (
        '00000000-0000-0000-0000-000000000001',
        (SELECT id FROM brands WHERE name = 'ZIC'),
        'ZIC GFT 75W-90',
        'Синтетическое трансмиссионное масло для механических коробок передач и ведущих мостов (API GL-4/GL-5).'
    )
    RETURNING id
)
INSERT INTO products (model_id, unit_id, name, sku, vendor_code, volume_value, base_price, old_price, stock_quantity, avito_url)
VALUES
    ((SELECT id FROM model_zic_trans), '10000000-0000-0000-0000-000000000001', 'Трансмиссионное масло ZIC GFT 75W-90, 4 л', 'ZIC-162629', '162629', 4.000, 3690.00, NULL, 8, 'https://avito.ru')
ON CONFLICT (sku) DO NOTHING;