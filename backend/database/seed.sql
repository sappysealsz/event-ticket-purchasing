-- Eventeny Seed Data
-- Run AFTER schema.sql:  mysql -u root -p eventeny < database/seed.sql

USE eventeny;

-- ─────────────────────────────────────────────────────────────────────────────
-- Events (dates 30-120 days in the future relative to current time)
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO events (title, description, location, event_date, image_url) VALUES
(
    'Neon Nights Music Festival',
    'A three-day outdoor music festival featuring top electronic, indie, and hip-hop artists. Expect stunning light installations, gourmet food trucks, and an unforgettable atmosphere under the stars.',
    'Centennial Park, Atlanta, GA',
    DATE_ADD(NOW(), INTERVAL 30 DAY),
    'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800'
),
(
    'TechConf 2026',
    'The Southeast''s premier technology conference covering AI, cloud infrastructure, mobile development, and startup ecosystems. Join 2,000+ engineers and founders for two days of talks and hands-on workshops.',
    'Georgia World Congress Center, Atlanta, GA',
    DATE_ADD(NOW(), INTERVAL 45 DAY),
    'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800'
),
(
    'Comedy Gala – Laugh Out Loud',
    'An evening of stand-up comedy featuring nationally recognised headliners and rising local talent. Dinner service available before the show.',
    'Fox Theatre, Atlanta, GA',
    DATE_ADD(NOW(), INTERVAL 60 DAY),
    'https://images.unsplash.com/photo-1527224538127-2104bb71c51b?w=800'
),
(
    'Atlanta Food & Wine Festival',
    'Celebrate the South''s culinary heritage with celebrity chefs, wine pairings, cooking demonstrations, and over 100 artisan food vendors across a stunning riverfront venue.',
    'Ponce City Market, Atlanta, GA',
    DATE_ADD(NOW(), INTERVAL 75 DAY),
    'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800'
),
(
    'Half Marathon – Run the Beltline',
    'Lace up for a scenic 13.1-mile journey along Atlanta''s iconic BeltLine trail. All fitness levels welcome. Finisher medals, post-race party, and timing chips included.',
    'Piedmont Park, Atlanta, GA',
    DATE_ADD(NOW(), INTERVAL 90 DAY),
    'https://images.unsplash.com/photo-1517931524326-bdd55a541177?w=800'
),
(
    'Broadway Comes to Atlanta – Hamilton',
    'The cultural phenomenon returns for a limited engagement. Experience the founding of America through hip-hop, jazz, and R&B in a sold-out run you won''t want to miss.',
    'Alliance Theatre, Atlanta, GA',
    DATE_ADD(NOW(), INTERVAL 120 DAY),
    'https://images.unsplash.com/photo-1503095396549-807759245b35?w=800'
);

-- ─────────────────────────────────────────────────────────────────────────────
-- Ticket types
-- ─────────────────────────────────────────────────────────────────────────────
INSERT INTO ticket_types (event_id, name, price, quantity, available) VALUES
-- Neon Nights Music Festival (id=1)
(1, 'Early Bird',         49.00, 200, 200),
(1, 'General Admission',  79.00, 500, 500),
(1, 'VIP',               149.00,  50,  50),
(1, 'Platinum Weekend',  299.00,  20,  20),

-- TechConf 2026 (id=2)
(2, 'Student',            29.00, 100, 100),
(2, 'General',            99.00, 400, 400),
(2, 'Professional',      199.00, 150, 150),
(2, 'VIP All-Access',    349.00,  30,  30),

-- Comedy Gala (id=3)
(3, 'Standard',           35.00, 300, 300),
(3, 'Premium (Front)',    65.00,  80,  80),
(3, 'Dinner + Show',     110.00,  60,  60),

-- Food & Wine Festival (id=4)
(4, 'Day Pass',           45.00, 600, 600),
(4, 'Weekend Pass',       80.00, 200, 200),
(4, 'VIP Tasting Pass',  150.00,  40,  40),

-- Half Marathon (id=5)
(5, 'Early Registration', 55.00, 300, 300),
(5, 'Standard Entry',     75.00, 500, 500),
(5, 'Elite Corral',       95.00,  50,  50),

-- Hamilton (id=6)
(6, 'Orchestra',         120.00, 200, 200),
(6, 'Mezzanine',          90.00, 150, 150),
(6, 'Balcony',            60.00, 100, 100),
(6, 'VIP Box',           250.00,  20,   3); -- low availability to test "sold out soon"
