CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE book (
    book_id SERIAL PRIMARY KEY,
    title VARCHAR(255),
    author VARCHAR(100),
    genre VARCHAR(50),
    price DECIMAL(10, 2),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO book (title, author, genre, price, description)
SELECT 
    'Title ' || g.id,
    'Author ' || (g.id % 1000),
    (CASE g.id % 5
        WHEN 0 THEN 'Fantasy'
        WHEN 1 THEN 'Sci-Fi'
        WHEN 2 THEN 'Mystery'
        WHEN 3 THEN 'Biography'
        ELSE 'History'
    END),
    (RANDOM() * 50 + 10)::DECIMAL(10, 2),
    'Description for book ' || g.id || '. This is a sample description.'
FROM 
    generate_series(1, 500000) AS g(id);

INSERT INTO book (author, genre) VALUES ('J.K. Rowling', 'Fantasy');

CREATE INDEX idx_book_author_gin 
ON book USING GIN (author gin_trgm_ops);

CREATE INDEX idx_book_genre_btree 
ON book (genre);

EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';

CREATE INDEX idx_book_genre_btree ON book (genre);
EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';

CREATE INDEX idx_book_fts 
ON book USING GIN (to_tsvector('english', title || ' ' || description));

EXPLAIN ANALYZE 
SELECT title, description FROM book 
WHERE to_tsvector('english', title || ' ' || description) @@ to_tsquery('english', 'sample & description');

CREATE INDEX IF NOT EXISTS idx_book_genre_btree ON book (genre);

CLUSTER book USING idx_book_genre_btree;

EXPLAIN ANALYZE SELECT * FROM book WHERE genre = 'Fantasy';