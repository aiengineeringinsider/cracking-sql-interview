\set VERBOSITY default
CREATE TABLE lab.reviews (
    review_id  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id   int      NOT NULL,
    line_no    int      NOT NULL,
    rating     smallint NOT NULL CHECK (rating BETWEEN 1 AND 5),
    body       text     CHECK (length(body) <= 2000),
    created_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (order_id, line_no) REFERENCES order_items (order_id, line_no),
    UNIQUE (order_id, line_no)           -- one review per purchased line
);
INSERT INTO lab.reviews (order_id, line_no, rating, body) VALUES (1001, 1, 5, 'Great screen');
INSERT INTO lab.reviews (order_id, line_no, rating) VALUES (1001, 1, 4);
INSERT INTO lab.reviews (order_id, line_no, rating) VALUES (1001, 9, 4);
INSERT INTO lab.reviews (order_id, line_no, rating) VALUES (1002, 1, 6);
