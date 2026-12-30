-- ==========================================
-- 1. Reference & Core Entities
-- ==========================================
INSERT INTO library.authors (full_name) VALUES ('Taras Shevchenko'),
                                               ('Lesya Ukrainka'),
                                               ('Ivan Franko'),
                                               ('George Orwell'),
                                               ('Agatha Christie'),
                                               ('Stephen King'),
                                               ('J.K. Rowling'),
                                               ('Ernest Hemingway'),
                                               ('Jane Austen'),
                                               ('Arthur Conan Doyle');
INSERT INTO library.categories (name) VALUES ('Fiction'),
                                             ('Science Fiction'),
                                             ('Fantasy'),
                                             ('Mystery'),
                                             ('Thriller'),
                                             ('Horror'),
                                             ('Romance'),
                                             ('Historical Fiction'),
                                             ('Biography'),
                                             ('Self-Help');

INSERT INTO library.books (isbn, publication_year, title) VALUES ('978-966-01-0001-1', 1840, 'Kobzar'),
                                                                 ('978-966-01-0002-8', 1911, 'The Forest Song'),
                                                                 ('978-966-01-0003-5', 1883, 'Zakhar Berkut'),
                                                                 ('978-0-452-28423-4', 1949, '1984'),
                                                                 ('978-0-06-207350-1', 1934, 'Murder on the Orient Express'),
                                                                 ('978-0-385-12167-5', 1977, 'The Shining'),
                                                                 ('978-0-7475-3269-9', 1997, 'Harry Potter and the Philosopher''s Stone'),
                                                                 ('978-0-684-80122-3', 1952, 'The Old Man and the Sea'),
                                                                 ('978-0-14-143951-8', 1813, 'Pride and Prejudice'),
                                                                 ('978-0-14-043786-7', 1902, 'The Hound of the Baskervilles');
INSERT INTO library.members (full_name, email, phone, registered_at, status) VALUES ('Oleksandr Kovalenko', 'o.kovalenko@example.com', '+380671234501', '2025-01-15', 'active'),
                                                                                    ('Iryna Melnyk', 'i.melnyk@example.com', '+380671234502', '2025-02-20', 'active'),
                                                                                    ('Dmytro Bondarenko', 'd.bondarenko@example.com', '+380671234503', '2025-03-10', 'active'),
                                                                                    ('Olena Tkachenko', 'o.tkachenko@example.com', '+380671234504', '2025-04-05', 'blocked'),
                                                                                    ('Andrii Kravchenko', 'a.kravchenko@example.com', '+380671234505', '2025-05-18', 'active'),
                                                                                    ('Nataliia Savchenko', 'n.savchenko@example.com', '+380671234506', '2025-06-22', 'active'),
                                                                                    ('Maksym Shevchuk', 'm.shevchuk@example.com', '+380671234507', '2025-07-30', 'active'),
                                                                                    ('Yuliia Poliakova', 'y.poliakova@example.com', '+380671234508', '2025-08-14', 'active'),
                                                                                    ('Serhii Moroz', 's.moroz@example.com', '+380671234509', '2025-09-01', 'blocked'),
                                                                                    ('Kateryna Lysenko', 'k.lysenko@example.com', '+380671234510', '2025-10-12', 'active');

-- ==========================================
-- 2. Junction Tables & Book Copies
-- ==========================================
INSERT INTO library.book_authors
SELECT book_id, author_id
FROM library.authors JOIN library.books on author_id = book_id RETURNING *;

INSERT INTO library.book_categories (book_id, category_id) VALUES (1, 1), (1, 8),
                                                                  (2, 3), (2, 7),
                                                                  (3, 8), (3, 1),
                                                                  (4, 2), (4, 1),
                                                                  (5, 4), (5, 5),
                                                                  (6, 6), (6, 5),
                                                                  (7, 3),
                                                                  (8, 1),
                                                                  (9, 7), (9, 1),
                                                                  (10, 4) RETURNING *;

INSERT INTO library.book_copies (book_id, date_added, book_code, status) VALUES (1, '2025-01-10', 'CP-001', 'on_shelf'),
                                                                                (1, '2025-01-10', 'CP-002', 'on_shelf'),
                                                                                (2, '2025-01-12', 'CP-003', 'on_shelf'),
                                                                                (3, '2025-01-15', 'CP-004', 'on_shelf'),
                                                                                (4, '2025-02-01', 'CP-005', 'on_shelf'),
                                                                                (4, '2025-02-01', 'CP-006', 'in_repair'),
                                                                                (5, '2025-02-10', 'CP-007', 'on_shelf'),
                                                                                (6, '2025-02-14', 'CP-008', 'on_shelf'),
                                                                                (7, '2025-03-01', 'CP-009', 'on_shelf'),
                                                                                (7, '2025-03-01', 'CP-010', 'on_shelf'),
                                                                                (7, '2025-03-05', 'CP-011', 'lost'),
                                                                                (8, '2025-03-10', 'CP-012', 'on_shelf'),
                                                                                (9, '2025-03-15', 'CP-013', 'on_shelf'),
                                                                                (9, '2025-03-15', 'CP-014', 'written_off'),
                                                                                (10, '2025-03-20', 'CP-015', 'on_shelf') RETURNING *;
-- ==========================================
-- 3. Transactional Data
-- ==========================================
INSERT INTO library.borrowings (book_copy_id, member_id, start_date, end_date, returned_date) VALUES (1, 1, '2025-11-01', '2025-11-15', '2025-11-14'),
                                                                                                     (2, 2, '2025-11-05', '2025-11-19', '2025-11-22'),
                                                                                                     (3, 3, '2025-11-10', '2025-11-24', '2025-11-20'),
                                                                                                     (4, 5, '2025-11-15', '2025-11-29', '2025-11-29'),
                                                                                                     (5, 6, '2025-12-01', '2025-12-15', '2025-12-12'),
                                                                                                     (1, 7, '2025-12-10', '2025-12-24', NULL),
                                                                                                     (7, 8, '2025-12-15', '2025-12-29', NULL),
                                                                                                     (8, 10, '2025-12-20', '2026-01-03', NULL),
                                                                                                     (9, 1, '2025-12-22', '2026-01-05', NULL),
                                                                                                     (12, 2, '2025-12-28', '2026-01-11', NULL) RETURNING *;
INSERT INTO library.reservations (member_id, book_id, borrowing_id, date_added, expires_at, status)
VALUES(1, 1, 1, '2025-01-10', '2025-10-20', 'fulfilled'),
      (1, 1, NULL, '2025-01-10', '2025-10-20', 'active'),
      (2, 1, 2, '2025-11-02', '2025-11-06', 'fulfilled'),
      (3, 2, 3, '2025-11-07', '2025-11-11', 'fulfilled'),
      (5, 4, NULL, '2025-12-25', '2025-12-30', 'active'),
      (6, 7, NULL, '2025-12-26', '2025-12-31', 'active'),
      (7, 5, NULL, '2025-12-27', '2026-01-01', 'active'),
      (8, 6, NULL, '2025-12-01', '2025-12-05', 'cancelled'),
      (10, 8, NULL, '2025-11-10', '2025-11-14', 'expired'),
      (2, 9, NULL, '2025-11-20', '2025-11-24', 'expired') RETURNING *;

INSERT INTO library.reviews (member_id, book_id, rate, date_added, comment_description)
VALUES
    (1, 1, 5, '2025-11-16', 'An absolute masterpiece of Ukrainian literature.'),
    (2, 1, 4, '2025-11-23', 'Very powerful poetry, though some parts are heavy.'),
    (3, 2, 5, '2025-11-21', 'Magical atmosphere and deeply touching story.'),
    (5, 3, 4, '2025-11-30', 'Great historical novel with strong characters.'),
    (6, 4, 5, '2025-12-13', 'Chillingly relevant even today. A must-read.'),
    (7, 5, 5, '2025-12-15', 'Classic Agatha Christie, did not see the ending coming!'),
    (8, 6, 4, '2025-12-18', 'Genuinely creepy and atmospheric.'),
    (10, 7, 5, '2025-12-20', 'Nostalgic and fun from start to finish.'),
    (1, 8, 3, '2025-12-22', 'Well written, but a bit slow for my taste.'),
    (2, 9, 5, '2025-12-24', 'Witty, charming, and timeless romance.') RETURNING *;

-- ==========================================
-- 4. UPDATE & DELETE Scenarios
-- ==========================================
UPDATE library.borrowings SET returned_date = '2025-12-23' WHERE borrowing_id = 6 RETURNING *;
UPDATE library.reservations SET status = 'cancelled' WHERE reservation_id = 5 RETURNING *;
UPDATE library.book_copies SET status = 'on_shelf' WHERE book_copy_id = 5 RETURNING *;
DELETE FROM library.book_copies WHERE book_copy_id = 6 RETURNING *;

-- Note on skipped DELETE operations (Task 04):
-- Physical DELETE is intentionally omitted for members, books, borrowings, and reservations
-- to preserve historical audit records and referential integrity (protected by FK constraints).
-- Instead of deleting, lifecycle changes are handled via status updates ('blocked', 'written_off', 'cancelled', 'expired').
