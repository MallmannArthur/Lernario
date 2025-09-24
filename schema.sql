
CREATE TABLE IF NOT EXISTS vocabulary (
    lemma TEXT PRIMARY KEY,
    status TEXT NOT NULL DEFAULT 'NEW' CHECK(status IN ('NEW', 'KNOWN', 'DIFFICULT')),
    seen_count INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS books (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS lessons (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    book_id INTEGER NOT NULL,
    lesson_number INTEGER NOT NULL,
    title TEXT, -- Título do capítulo, opcional
    FOREIGN KEY(book_id) REFERENCES books(id),
    UNIQUE(book_id, lesson_number)
);

CREATE TABLE IF NOT EXISTS processed_tokens (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    lesson_id INTEGER NOT NULL,
    token_index INTEGER NOT NULL,      -- Posição do token na lição (0, 1, 2...)
    original_text TEXT NOT NULL,       -- "vorgestellt ", "Ich ", etc. (com espaço)
    lemma TEXT NOT NULL,               -- "vorstellen", "ich"
    is_word BOOLEAN NOT NULL,          -- True se for uma palavra rastreável
    FOREIGN KEY(lesson_id) REFERENCES lessons(id)
);