CREATE SCHEMA IF NOT EXISTS library;

CREATE TABLE library.members (
    member_id bigserial PRIMARY KEY,
    full_name varchar(50) NOT NULL,
    email varchar(100) NOT NULL UNIQUE,
    phone varchar(20) NOT NULL,
    registered_at date NOT NULL DEFAULT (current_date),
    status varchar(20) NOT NULL CHECK (status in ('active', 'blocked')) DEFAULT ('active')
);

CREATE TABLE library.borrowings (
    borrowing_id bigserial PRIMARY KEY,
    book_copy_id bigint NOT NULL,
    member_id bigint NOT NULL REFERENCES library.members(member_id),
    start_date date NOT NULL,
    end_date date NOT NULL,
    returned_date date NULL,
    CHECK ( end_date >= start_date),
    CHECK ( returned_date IS NULL  OR returned_date >= start_date )
);

CREATE TABLE library.books (
    book_id bigserial PRIMARY KEY,
    isbn varchar(100) NOT NULL UNIQUE,
    publication_year int NOT NULL,
    title varchar(100) NOT NULL
);

CREATE TABLE library.authors (
  author_id bigserial PRIMARY KEY,
  full_name varchar(100) NOT NULL
);

CREATE TABLE library.book_authors (
  book_id bigint NOT NULL REFERENCES library.books(book_id),
  author_id bigint NOT NULL REFERENCES library.authors(author_id),
  primary key (book_id, author_id)
);

CREATE TABLE library.categories (
    category_id bigserial PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE
);

CREATE TABLE library.book_categories (
  book_id bigint NOT NULL REFERENCES library.books(book_id),
  category_id bigint NOT NULL REFERENCES library.categories(category_id),
  primary key (book_id, category_id)
);

CREATE TABLE library.book_copies (
    book_copy_id bigserial PRIMARY KEY,
    book_id bigint NOT NULL REFERENCES library.books(book_id),
    date_added date NOT NULL,
    book_code varchar(100) NOT NULL UNIQUE,
    status varchar(50) NOT NULL CHECK ( status IN ('on_shelf', 'in_repair', 'lost', 'written_off')) DEFAULT ('on_shelf')
);

CREATE TABLE library.reservations (
    reservation_id bigserial PRIMARY KEY,
    member_id bigint NOT NULL REFERENCES library.members(member_id),
    book_id bigint NOT NULL REFERENCES library.books(book_id),
    borrowing_id bigint UNIQUE NULL REFERENCES library.borrowings(borrowing_id),
    date_added date NOT NULL,
    expires_at date NOT NULL CHECK ( expires_at > date_added ),
    status varchar(50) NOT NULL CHECK (status IN ('active', 'fulfilled','cancelled', 'expired')) DEFAULT ('active')
);

CREATE TABLE library.reviews (
    review_id bigserial PRIMARY KEY,
    member_id bigint NOT NULL REFERENCES library.members(member_id),
    book_id bigint NOT NULL REFERENCES library.books(book_id),
    rate int CHECK (rate BETWEEN 1 AND 5),
    date_added date NOT NULL DEFAULT (current_date),
    comment_description varchar(1000),

    unique (member_id, book_id)
);

ALTER TABLE library.borrowings ADD
    FOREIGN KEY (book_copy_id) REFERENCES library.book_copies(book_copy_id);

CREATE INDEX idx_book_title ON library.books (title);

CREATE UNIQUE INDEX idx_book_copy_id ON library.borrowings (book_copy_id) WHERE returned_date IS NULL;
