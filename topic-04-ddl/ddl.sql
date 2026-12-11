-- ================================================================
-- SQL DDL TEMPLATE (TOPIC 04)
-- ================================================================
-- WHAT SHOULD BE ADDED HERE:
-- 1) Full PostgreSQL DDL for your finalized schema.
-- 2) CREATE TABLE statements for all entities from your ER diagram.
-- 3) Primary keys, foreign keys, NOT NULL, UNIQUE, CHECK constraints.
-- 4) Indexes for important search/join columns.
-- 5) Clean structure and comments (group by tables/constraints/indexes).
--
-- RECOMMENDED ORDER:
-- 1) Tables
-- 2) Constraints (if not inline)
-- 3) Indexes
--
-- TEAM NOTE:
-- Add short attribution comments for who implemented which part.
-- Example:
-- [Name] - users, roles, permissions tables
-- [Name] - orders, payments, invoices tables
--
-- IMPORTANT:
-- The script must run in PostgreSQL and produce a working schema that
-- matches your approved ER diagram and conceptual schema.
-- Submit this as one SQL file.
-- ================================================================

-- Add your DDL below this line


-- 1. Schema
CREATE SCHEMA IF NOT EXISTS library;

-- ============================================================
-- 2. Tables
-- ============================================================

-- Library members (MVP)
CREATE TABLE library.members (
    member_id bigserial PRIMARY KEY,
    full_name varchar(50) NOT NULL,
    contact_info varchar(100)
);

-- Book categories (Final Version)
CREATE TABLE library.categories (
    category_id bigserial PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE
);

-- Books catalog (MVP + Final Version fields)
CREATE TABLE library.books (
    book_id bigserial PRIMARY KEY,
    category_id bigint NOT NULL,
    authors varchar(1000) NOT NULL,
    isbn varchar(100) NOT NULL UNIQUE,
    publication_year int NOT NULL,
    title varchar(100) NOT NULL
);

-- Physical copies of books (Final Version)
CREATE TABLE library.book_copies (
    book_copy_id bigserial PRIMARY KEY,
    book_id bigint NOT NULL REFERENCES library.books(book_id),
    date_added date NOT NULL,
    book_code varchar(100) NOT NULL UNIQUE,
    status varchar(50)
);

-- Borrowing records and reading history (MVP)
CREATE TABLE library.borrowings (
    borrowings_id bigserial PRIMARY KEY,
    book_copy_id bigint NOT NULL,
    member_id bigint NOT NULL REFERENCES library.members(member_id),
    start_date date NOT NULL,
    end_date date NOT NULL,
    returned_date date
);

-- Member reviews and ratings 1–5 (Final Version)
CREATE TABLE library.reviews (
    review_id bigserial PRIMARY KEY,
    member_id bigint NOT NULL REFERENCES library.members(member_id),
    book_id bigint NOT NULL REFERENCES library.books(book_id),
    rate int CHECK (rate BETWEEN 1 AND 5),
    date_added date NOT NULL,
    comment_description varchar(1000)
);

-- Book reservations (Final Version)
CREATE TABLE library.reservations (
    reservation_id bigserial PRIMARY KEY,
    member_id bigint NOT NULL REFERENCES library.members(member_id),
    book_id bigint NOT NULL REFERENCES library.books(book_id),
    date_added date NOT NULL,
    status varchar(50) NOT NULL
);

-- ============================================================
-- 3. Additional Foreign Key Constraints
-- ============================================================

ALTER TABLE library.books
    ADD CONSTRAINT fk_books_category
    FOREIGN KEY (category_id) REFERENCES library.categories(category_id);

ALTER TABLE library.borrowings
    ADD CONSTRAINT fk_borrowings_book_copy
    FOREIGN KEY (book_copy_id) REFERENCES library.book_copies(book_copy_id);

-- ============================================================
-- 4. Indexes
-- ============================================================

-- Index for faster book search by title
CREATE INDEX idx_book_title ON library.books (title);
