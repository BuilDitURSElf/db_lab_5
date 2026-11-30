USE library;

-- F2.1
SELECT b.title, b.price,
       (SELECT AVG(x.price) FROM book x) AS average_price
FROM book b
WHERE b.price > (SELECT AVG(x.price) FROM book x)
ORDER BY b.price DESC, b.title;

-- F2.2a
SELECT b.book_id, b.title
FROM book b
WHERE NOT EXISTS (
    SELECT * FROM loan l WHERE l.book_id = b.book_id
)
ORDER BY b.title;

-- F2.2b
SELECT m.member_id, m.name
FROM member m
WHERE NOT EXISTS (
    SELECT * FROM loan l WHERE l.member_id = m.member_id
)
ORDER BY m.name;

-- F2.3a
SELECT c.name AS category_name, b.title, b.price
FROM category c
JOIN book b ON b.category_id = c.category_id
WHERE b.price = (
    SELECT MAX(x.price)
    FROM book x
    WHERE x.category_id = c.category_id
)
ORDER BY c.name, b.title;

-- F2.3b
SELECT b.title, b.price, c.name AS category_name
FROM book b
JOIN category c ON c.category_id = b.category_id
WHERE b.price > (
    SELECT AVG(x.price)
    FROM book x
    WHERE x.category_id = b.category_id
)
ORDER BY c.name, b.price DESC;

-- F2.4a
SELECT (
    SELECT AVG(member_loans.loan_count)
    FROM (
        SELECT m.member_id, COUNT(l.loan_id) AS loan_count
        FROM member m
        LEFT JOIN loan l ON l.member_id = m.member_id
        GROUP BY m.member_id
    ) AS member_loans
) AS average_loans_per_member;

SELECT m.member_id, m.name, COUNT(l.loan_id) AS loan_count
FROM member m
LEFT JOIN loan l ON l.member_id = m.member_id
GROUP BY m.member_id, m.name
HAVING COUNT(l.loan_id) > (
    SELECT AVG(member_loans.loan_count)
    FROM (
        SELECT m2.member_id, COUNT(l2.loan_id) AS loan_count
        FROM member m2
        LEFT JOIN loan l2 ON l2.member_id = m2.member_id
        GROUP BY m2.member_id
    ) AS member_loans
)
ORDER BY loan_count DESC, m.name;

-- F2.4b
SELECT DISTINCT a.author_id, a.name
FROM author a
WHERE EXISTS (
    SELECT *
    FROM book b
    WHERE b.author_id = a.author_id
      AND EXISTS (
          SELECT * FROM loan l WHERE l.book_id = b.book_id
      )
)
ORDER BY a.name;

-- F2.5a
SELECT b.book_id, b.title,
       COUNT(r.review_id) AS review_count,
       COALESCE(AVG(r.rating), 0) AS average_rating,
       CASE
           WHEN COUNT(r.review_id) = 0 THEN 'No review'
           WHEN AVG(r.rating) >= 4.5 THEN 'Excellent'
           WHEN AVG(r.rating) >= 3.5 THEN 'Good'
           ELSE 'Fair'
       END AS rating_label
FROM book b
LEFT JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
ORDER BY b.title;

-- F2.5b
SELECT b.book_id, b.title, AVG(r.rating) AS average_rating
FROM book b
JOIN review r ON r.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (
    SELECT AVG(r2.rating) FROM review r2
)
ORDER BY average_rating DESC, b.title;

-- F2.6a
SELECT country FROM author
UNION
SELECT country FROM publisher
ORDER BY country;

-- F2.6b
SELECT country FROM author
INTERSECT
SELECT country FROM publisher
ORDER BY country;

-- F2.6c
SELECT country FROM author
EXCEPT
SELECT country FROM publisher
ORDER BY country;

-- F2.6d
SELECT name, 'Author' AS person_type FROM author
UNION ALL
SELECT name, 'Member' AS person_type FROM member
ORDER BY name;
