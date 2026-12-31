# The Royale Library

These are the English editions used for the ten offline volumes. The app stores chapter text in UTF-8 JSON. It uses the source books in reading order, including front matter and notes. Page divisions, line wrapping and type are specific to this reader. Illustrations, ebook distribution headers and site navigation are outside the reading text.

| Work | Author or edition | Source |
| --- | --- | --- |
| The Holy Bible | World English Bible, 66-book edition with preface, references and glossary | [eBible.org](https://ebible.org/engwebp/) · [USFM archive](https://ebible.org/Scriptures/engwebp_usfm.zip) |
| The Odyssey | Homer, translated by Samuel Butler | [Text 1727](https://www.gutenberg.org/ebooks/1727) |
| The Art of War | Sun Tzu, translated and annotated by Lionel Giles | [Text 132](https://www.gutenberg.org/ebooks/132) |
| Meditations | Marcus Aurelius, translated by Meric Casaubon | [Text 2680](https://www.gutenberg.org/ebooks/2680) |
| The Divine Comedy | Dante Alighieri, translated by Henry Wadsworth Longfellow | [Text 1004](https://www.gutenberg.org/ebooks/1004) |
| Dracula | Bram Stoker | [Text 345](https://www.gutenberg.org/ebooks/345) |
| Frankenstein | Mary Shelley | [Text 84](https://www.gutenberg.org/ebooks/84) |
| The Count of Monte Cristo | Alexandre Dumas with Auguste Maquet | [Text 1184](https://www.gutenberg.org/ebooks/1184) |
| The Republic | Plato, translated by Benjamin Jowett | [Text 1497](https://www.gutenberg.org/ebooks/1497) |
| Moby-Dick | Herman Melville | [Text 2701](https://www.gutenberg.org/ebooks/2701) |

The Bible text comes from the public-domain World English Bible. Its verse notes and cross references follow each chapter. The other nine editions are public-domain texts in the United States, sourced from Project Gutenberg. Copyright terms vary by country.

## Rebuilding

The bundled volumes are ready to use. To rebuild them with Python 3, place the USFM archive in `dev/book_text/engwebp_usfm.zip`. Save each corresponding plain text edition from `https://www.gutenberg.org/cache/epub/NUMBER/pgNUMBER.txt` as `dev/book_text/NUMBER.txt`. Run `python dev/bind.py`. The script checks chapter counts for these particular editions. If upstream formatting changes, review the heading rules before replacing any volume.
