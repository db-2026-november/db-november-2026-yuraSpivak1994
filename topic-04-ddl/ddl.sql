--DROP IF NEED
--DROP SCHEMA IF EXISTS library CASCADE;

CREATE SCHEMA IF NOT EXISTS library;
CREATE TABLE library.members (
    member_id bigserial PRIMARY KEY,
    full_name varchar(100) NOT NULL,
    email varchar(100) NOT NULL CONSTRAINT uq_members_email UNIQUE,
    phone varchar(20) NOT NULL,
    registered_at date NOT NULL DEFAULT (current_date),
    status varchar(20) NOT NULL CONSTRAINT chk_members_status CHECK (status in ('active', 'blocked')) DEFAULT ('active')
);

CREATE TABLE library.borrowings (
    borrowing_id bigserial PRIMARY KEY,
    book_copy_id bigint NOT NULL,
    member_id bigint NOT NULL CONSTRAINT fk_borrowings_member REFERENCES library.members(member_id),
    start_date date NOT NULL,
    end_date date NOT NULL,
    returned_date date NULL,
    CONSTRAINT chk_borrowings_dates CHECK (end_date >= start_date),
    CONSTRAINT chk_borrowings_returned_date CHECK (returned_date IS NULL OR returned_date >= start_date)
);

CREATE TABLE library.books (
    book_id bigserial PRIMARY KEY,
    isbn varchar(17) NOT NULL CONSTRAINT uq_books_isbn UNIQUE,
    publication_year int NOT NULL CONSTRAINT chk_books_publication_year CHECK (publication_year BETWEEN 1450 AND EXTRACT(YEAR FROM current_date)),
    title varchar(255) NOT NULL
);

CREATE TABLE library.authors (
  author_id bigserial PRIMARY KEY,
  full_name varchar(100) NOT NULL
);

CREATE TABLE library.book_authors (
  book_id bigint NOT NULL CONSTRAINT fk_book_authors_book
      REFERENCES library.books(book_id) ON DELETE CASCADE,
  author_id bigint NOT NULL CONSTRAINT fk_book_authors_author
      REFERENCES library.authors(author_id) ON DELETE CASCADE,
  primary key (book_id, author_id)
);

CREATE TABLE library.categories (
    category_id bigserial PRIMARY KEY,
    name varchar(100) NOT NULL CONSTRAINT uq_categories_name UNIQUE
);

CREATE TABLE library.book_categories (
  book_id bigint NOT NULL CONSTRAINT fk_book_categories_book REFERENCES library.books(book_id) ON DELETE CASCADE,
  category_id bigint NOT NULL CONSTRAINT fk_book_categories_category REFERENCES library.categories(category_id) ON DELETE CASCADE,
  primary key (book_id, category_id)
);

CREATE TABLE library.book_copies (
    book_copy_id bigserial PRIMARY KEY,
    book_id bigint NOT NULL CONSTRAINT fk_book_copies_book REFERENCES library.books(book_id),
    date_added date NOT NULL,
    book_code varchar(100) NOT NULL CONSTRAINT uq_book_copies_book_code UNIQUE,
    status varchar(20) NOT NULL CONSTRAINT chk_book_copies_status CHECK (status IN ('on_shelf', 'in_repair', 'lost', 'written_off')) DEFAULT ('on_shelf')
);

CREATE TABLE library.reservations (
    reservation_id bigserial PRIMARY KEY,
    member_id bigint NOT NULL CONSTRAINT fk_reservations_member REFERENCES library.members(member_id),
    book_id bigint NOT NULL CONSTRAINT fk_reservations_book REFERENCES library.books(book_id),
    borrowing_id bigint NULL CONSTRAINT uq_reservations_borrowing UNIQUE CONSTRAINT fk_reservations_borrowing REFERENCES library.borrowings(borrowing_id),
    date_added date NOT NULL,
    expires_at date NOT NULL,
    status varchar(20) NOT NULL
        CONSTRAINT chk_reservations_status
            CHECK (status IN ('active', 'fulfilled', 'cancelled', 'expired')) DEFAULT ('active'),
    CONSTRAINT chk_reservations_expiry CHECK (expires_at > date_added),
    CONSTRAINT chk_reservations_fulfilled_borrowing CHECK ( (status = 'fulfilled') = (borrowing_id IS NOT NULL) )

);

CREATE TABLE library.reviews (
    review_id bigserial PRIMARY KEY,
    member_id bigint NOT NULL CONSTRAINT fk_reviews_member REFERENCES library.members(member_id),
    book_id bigint NOT NULL CONSTRAINT fk_reviews_book REFERENCES library.books(book_id),
    rate int NOT NULL CONSTRAINT chk_reviews_rate CHECK (rate BETWEEN 1 AND 5),
    date_added date NOT NULL DEFAULT (current_date),
    comment_description varchar(1000),

    CONSTRAINT uq_reviews_member_book UNIQUE (member_id, book_id)
);

ALTER TABLE library.borrowings ADD
    CONSTRAINT fk_borrowings_book_copy FOREIGN KEY (book_copy_id) REFERENCES library.book_copies(book_copy_id);

CREATE INDEX idx_book_title ON library.books (title);
CREATE INDEX idx_borrowings_member_id ON library.borrowings (member_id);
CREATE INDEX idx_book_copies_book_id ON library.book_copies (book_id);
CREATE INDEX idx_reservations_member_id ON library.reservations (member_id);
CREATE INDEX idx_reservations_book_id ON library.reservations (book_id);
CREATE INDEX idx_reviews_book_id ON library.reviews (book_id);
CREATE INDEX idx_book_authors_author_id ON library.book_authors (author_id);
CREATE INDEX idx_book_categories_category_id ON library.book_categories (category_id);

CREATE UNIQUE INDEX uq_borrowings_active_copy ON library.borrowings (book_copy_id) WHERE returned_date IS NULL;
CREATE UNIQUE INDEX uq_reservations_active_member_book ON library.reservations (member_id, book_id) WHERE status = 'active';
