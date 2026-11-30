-- =====================================================================
--  ALGEBRA RELAZIONALE -> MySQL : script di laboratorio
--  Prof. Francesco Dicara - I.I.S.S. Galileo Galilei, Ostiglia (MN)
--
--  Crea le tabelle usate nelle slide e contiene tutte le query,
--  ognuna preceduta dalla sua espressione algebrica.
--  Ogni gruppo di esempi ha un proprio database, perche' nelle slide
--  tabelle con lo stesso nome (es. Studenti) hanno schemi diversi.
--
--  Testato su MySQL 8.x / MariaDB 10.x.
--  INTERSECT ed EXCEPT richiedono MySQL >= 8.0.31 (MariaDB >= 10.3).
--  Le chiavi esterne sono scritte come FOREIGN KEY separato:
--  in MySQL 8.x un REFERENCES scritto accanto alla colonna viene ignorato.
-- =====================================================================


-- =====================================================================
-- 1) OPERATORI DI BASE: selezione, proiezione, rinomina, insiemi
-- =====================================================================
DROP DATABASE IF EXISTS algebra_base;
CREATE DATABASE algebra_base;
USE algebra_base;

CREATE TABLE Studenti (
  ID_Studente INT          PRIMARY KEY,
  Nome        VARCHAR(30)  NOT NULL,
  Cognome     VARCHAR(30)  NOT NULL,
  Corso       ENUM('Informatica', 'Matematica') NOT NULL
);
INSERT INTO Studenti VALUES
  (1, 'Marco', 'Rossi',   'Informatica'),
  (2, 'Laura', 'Bianchi', 'Matematica'),
  (3, 'Sara',  'Verdi',   'Informatica');

CREATE TABLE Robotica (                -- relazione R
  ID_Studente INT          PRIMARY KEY,
  Nome        VARCHAR(30)  NOT NULL
);
CREATE TABLE Teatro (                  -- relazione S
  ID_Studente INT          PRIMARY KEY,
  Nome        VARCHAR(30)  NOT NULL
);
INSERT INTO Robotica VALUES (1, 'Marco'), (3, 'Sara');
INSERT INTO Teatro   VALUES (2, 'Laura'), (3, 'Sara');

-- σ Corso='Informatica' (Studenti)                       -> Marco, Sara
SELECT * FROM Studenti WHERE Corso = 'Informatica';

-- π Nome, Cognome (Studenti)
SELECT Nome, Cognome FROM Studenti;

-- π Corso (Studenti): senza DISTINCT 3 righe, con DISTINCT 2 righe
SELECT Corso FROM Studenti;
SELECT DISTINCT Corso FROM Studenti;

-- π Nome (σ Corso='Informatica' (Studenti))
SELECT Nome FROM Studenti WHERE Corso = 'Informatica';

-- ρ Studente <- Nome (π Nome (Studenti))
SELECT Nome AS Studente FROM Studenti;

-- Self join: coppie di studenti dello stesso corso       -> Marco | Sara
SELECT S1.Nome AS Studente1, S2.Nome AS Studente2
FROM Studenti AS S1
JOIN Studenti AS S2 ON S1.Corso = S2.Corso
                   AND S1.ID_Studente < S2.ID_Studente;

-- R ∪ S                                                  -> Marco, Laura, Sara
SELECT ID_Studente, Nome FROM Robotica
UNION
SELECT ID_Studente, Nome FROM Teatro;

-- UNION ALL (non e' un operatore dell'algebra): 4 righe, Sara due volte
SELECT ID_Studente, Nome FROM Robotica
UNION ALL
SELECT ID_Studente, Nome FROM Teatro;

-- R ∩ S                                                  -> Sara
SELECT ID_Studente, Nome FROM Robotica
INTERSECT
SELECT ID_Studente, Nome FROM Teatro;

-- R − S                                                  -> Marco
SELECT ID_Studente, Nome FROM Robotica
EXCEPT
SELECT ID_Studente, Nome FROM Teatro;

-- R ∩ S e R − S senza INTERSECT/EXCEPT (versioni meno recenti)
SELECT ID_Studente, Nome FROM Robotica
WHERE ID_Studente IN (SELECT ID_Studente FROM Teatro);

SELECT ID_Studente, Nome FROM Robotica
WHERE ID_Studente NOT IN (SELECT ID_Studente FROM Teatro);


-- =====================================================================
-- 2) JOIN: prodotto cartesiano, equi join, join naturale, outer join
-- =====================================================================
DROP DATABASE IF EXISTS algebra_join;
CREATE DATABASE algebra_join;
USE algebra_join;

CREATE TABLE Corsi (
  ID_Corso CHAR(2)      PRIMARY KEY,
  Docente  VARCHAR(30)  NOT NULL
);
CREATE TABLE Studenti (
  ID_Studente INT          PRIMARY KEY,
  Nome        VARCHAR(30)  NOT NULL,
  ID_Corso    CHAR(2),                 -- NULL ammesso (Laura)
  FOREIGN KEY (ID_Corso) REFERENCES Corsi(ID_Corso)
);
INSERT INTO Corsi VALUES ('C1', 'Prof. Neri'), ('C3', 'Prof.ssa Verdi');
INSERT INTO Studenti VALUES (1, 'Marco', 'C1'), (2, 'Laura', NULL), (3, 'Sara', 'C3');

CREATE TABLE Dipendenti (
  ID_Dip  INT          PRIMARY KEY,
  Nome    VARCHAR(30)  NOT NULL,
  Cognome VARCHAR(30)  NOT NULL
);
CREATE TABLE Progetti (
  ID_Progetto   INT          PRIMARY KEY,
  Nome_Progetto VARCHAR(30)  NOT NULL,
  ID_Dip        INT,
  FOREIGN KEY (ID_Dip) REFERENCES Dipendenti(ID_Dip)
);
INSERT INTO Dipendenti VALUES (1, 'Marco', 'Rossi'), (2, 'Laura', 'Bianchi'), (3, 'Sara', 'Verdi');
INSERT INTO Progetti VALUES (101, 'ProgettoAlpha', 1), (102, 'ProgettoBeta', 2), (103, 'ProgettoGamma', NULL);

-- Studenti × Corsi: 3 · 2 = 6 righe
SELECT * FROM Studenti CROSS JOIN Corsi;

-- σ θ (Studenti × Corsi): prodotto + selezione           -> 2 righe
SELECT * FROM Studenti, Corsi
WHERE Studenti.ID_Corso = Corsi.ID_Corso;

-- Studenti ⋈ θ Corsi: equi join                          -> 2 righe, grado 5
SELECT * FROM Studenti
JOIN Corsi ON Studenti.ID_Corso = Corsi.ID_Corso;

-- Equi join con alias e lista esplicita di colonne (π)
SELECT S.ID_Studente, S.Nome, S.ID_Corso, C.Docente
FROM Studenti AS S
JOIN Corsi    AS C ON S.ID_Corso = C.ID_Corso;

-- Studenti ⋈ Corsi: join naturale                        -> 2 righe, grado 4
SELECT * FROM Studenti NATURAL JOIN Corsi;
SELECT * FROM Studenti JOIN Corsi USING (ID_Corso);

-- Studenti ⟕ Corsi: left outer join                      -> Laura con NULL
SELECT S.ID_Studente, S.Nome, S.ID_Corso, C.Docente
FROM Studenti S
LEFT JOIN Corsi C ON S.ID_Corso = C.ID_Corso;

-- Dipendenti ⟕ Progetti                                  -> Sara con NULL
SELECT D.ID_Dip, D.Nome, D.Cognome, P.ID_Progetto, P.Nome_Progetto
FROM Dipendenti D
LEFT JOIN Progetti P ON D.ID_Dip = P.ID_Dip;

-- Dipendenti ⟖ Progetti                                  -> ProgettoGamma con NULL
SELECT D.ID_Dip, D.Nome, D.Cognome, P.ID_Progetto, P.Nome_Progetto
FROM Dipendenti D
RIGHT JOIN Progetti P ON D.ID_Dip = P.ID_Dip;

-- Dipendenti ⟗ Progetti = (⟕) ∪ (⟖)   (MySQL non ha FULL OUTER JOIN)
SELECT D.ID_Dip, D.Nome, D.Cognome, P.ID_Progetto, P.Nome_Progetto
FROM Dipendenti D LEFT JOIN Progetti P ON D.ID_Dip = P.ID_Dip
UNION
SELECT D.ID_Dip, D.Nome, D.Cognome, P.ID_Progetto, P.Nome_Progetto
FROM Dipendenti D RIGHT JOIN Progetti P ON D.ID_Dip = P.ID_Dip;

-- Dipendenti senza progetti: π ID_Dip (Dipendenti) − π ID_Dip (Progetti)
SELECT D.Nome, D.Cognome
FROM Dipendenti D
LEFT JOIN Progetti P ON D.ID_Dip = P.ID_Dip
WHERE P.ID_Progetto IS NULL;                             -- Sara Verdi

-- Trappola: NOT IN con un NULL nella sottoquery non restituisce nulla!
SELECT Nome, Cognome FROM Dipendenti
WHERE ID_Dip NOT IN (SELECT ID_Dip FROM Progetti);       -- 0 righe

SELECT Nome, Cognome FROM Dipendenti D
WHERE NOT EXISTS (SELECT * FROM Progetti P WHERE P.ID_Dip = D.ID_Dip);  -- Sara Verdi


-- =====================================================================
-- 3) ESERCIZI: Dipendenti/Progetti e Clienti/Ordini
-- =====================================================================
DROP DATABASE IF EXISTS algebra_esercizi;
CREATE DATABASE algebra_esercizi;
USE algebra_esercizi;

CREATE TABLE Dipendenti (
  ID_Dipendente INT          PRIMARY KEY,
  Nome          VARCHAR(30)  NOT NULL,
  Cognome       VARCHAR(30)  NOT NULL
);
CREATE TABLE Progetti (
  ID_Progetto   INT          PRIMARY KEY,
  Nome_Progetto VARCHAR(30)  NOT NULL,
  ID_Dipendente INT,
  FOREIGN KEY (ID_Dipendente) REFERENCES Dipendenti(ID_Dipendente)
);
INSERT INTO Dipendenti VALUES
  (1, 'Marco', 'Rossi'), (2, 'Laura', 'Bianchi'), (3, 'Sara', 'Verdi'), (4, 'Luca', 'Neri');
INSERT INTO Progetti VALUES
  (101, 'ProgettoAlpha', 1), (102, 'ProgettoBeta', 2),
  (103, 'ProgettoGamma', 3), (104, 'ProgettoDelta', NULL);

CREATE TABLE Clienti (
  ID_Cliente INT          PRIMARY KEY,
  Nome       VARCHAR(30)  NOT NULL,
  Citta      VARCHAR(30)  NOT NULL
);
CREATE TABLE Ordini (
  ID_Ordine  INT          PRIMARY KEY,
  Prodotto   VARCHAR(30)  NOT NULL,
  ID_Cliente INT,
  FOREIGN KEY (ID_Cliente) REFERENCES Clienti(ID_Cliente)
);
INSERT INTO Clienti VALUES
  (1, 'Anna', 'Roma'), (2, 'Luca', 'Milano'), (3, 'Maria', 'Torino'), (4, 'Marco', 'Napoli');
INSERT INTO Ordini VALUES
  (101, 'Laptop', 1), (102, 'Smartphone', 2), (103, 'Tablet', 3), (104, 'Monitor', NULL);

-- Selezione 1: σ ID_Dipendente > 2 (Dipendenti)
SELECT * FROM Dipendenti WHERE ID_Dipendente > 2;
-- Selezione 2: σ ID_Dipendente IS NULL (Progetti)
SELECT * FROM Progetti WHERE ID_Dipendente IS NULL;
-- Selezione 3: σ ID_Progetto > 102 (Progetti)
SELECT * FROM Progetti WHERE ID_Progetto > 102;

-- Proiezione 1: π Nome, Cognome (Dipendenti)
SELECT Nome, Cognome FROM Dipendenti;
-- Proiezione 2: π Nome_Progetto (Progetti)
SELECT Nome_Progetto FROM Progetti;
-- Proiezione 3: π ID_Dipendente, Cognome (Dipendenti)
SELECT ID_Dipendente, Cognome FROM Dipendenti;

-- Equi join 1: π Nome_Progetto, Nome (Progetti ⋈ θ Dipendenti)
SELECT P.Nome_Progetto, D.Nome
FROM Progetti P
JOIN Dipendenti D ON P.ID_Dipendente = D.ID_Dipendente;
-- Equi join 2: σ Progetti.ID_Dipendente > 2 (Progetti ⋈ θ Dipendenti)
SELECT *
FROM Progetti P
JOIN Dipendenti D ON P.ID_Dipendente = D.ID_Dipendente
WHERE P.ID_Dipendente > 2;
-- Equi join 3: π Nome_Progetto, Nome (σ ID_Progetto > 102 (Progetti ⋈ θ Dipendenti))
SELECT P.Nome_Progetto, D.Nome
FROM Progetti P
JOIN Dipendenti D ON P.ID_Dipendente = D.ID_Dipendente
WHERE P.ID_Progetto > 102;

-- Join naturale 1
SELECT Nome_Progetto, Nome FROM Progetti NATURAL JOIN Dipendenti;
-- Join naturale 2
SELECT * FROM Progetti NATURAL JOIN Dipendenti WHERE ID_Dipendente > 2;
-- Join naturale 3
SELECT Nome_Progetto, Nome FROM Progetti NATURAL JOIN Dipendenti WHERE ID_Progetto > 102;

-- Clienti 1: clienti di Roma e prodotti acquistati       -> Anna | Laptop
SELECT C.Nome, O.Prodotto
FROM Clienti C
JOIN Ordini O ON C.ID_Cliente = O.ID_Cliente
WHERE C.Citta = 'Roma';
-- Clienti 2: ordini con ID > 102                         -> Maria | Tablet
SELECT C.Nome, O.Prodotto
FROM Clienti C
JOIN Ordini O ON C.ID_Cliente = O.ID_Cliente
WHERE O.ID_Ordine > 102;
-- Clienti 3: clienti con ID > 2                          -> Maria | Tablet
SELECT C.Nome, O.Prodotto
FROM Clienti C
JOIN Ordini O ON C.ID_Cliente = O.ID_Cliente
WHERE C.ID_Cliente > 2;

-- Piano di esecuzione (solo MySQL >= 8.0.16; su MariaDB usare EXPLAIN)
-- EXPLAIN FORMAT=TREE
-- SELECT C.Nome, O.Prodotto
-- FROM Clienti C JOIN Ordini O ON C.ID_Cliente = O.ID_Cliente
-- WHERE C.Citta = 'Roma';


-- =====================================================================
-- 4) ESERCIZI: Studenti/Esami
-- =====================================================================
DROP DATABASE IF EXISTS algebra_esami;
CREATE DATABASE algebra_esami;
USE algebra_esami;

CREATE TABLE Studenti (
  ID_Studente INT          PRIMARY KEY,
  Nome        VARCHAR(30)  NOT NULL,
  Classe      CHAR(2)      NOT NULL
);
CREATE TABLE Esami (
  ID_Esame    INT          PRIMARY KEY,
  Materia     ENUM('Matematica', 'Inglese', 'Fisica', 'Chimica', 'Storia') NOT NULL,
  ID_Studente INT          NOT NULL,
  FOREIGN KEY (ID_Studente) REFERENCES Studenti(ID_Studente)
);
INSERT INTO Studenti VALUES
  (1, 'Marco', '5A'), (2, 'Anna', '5B'), (3, 'Luca', '4A'), (4, 'Sara', '5A'), (5, 'Maria', '4B');
INSERT INTO Esami VALUES
  (101, 'Matematica', 1), (102, 'Inglese', 2), (103, 'Fisica', 1), (104, 'Chimica', 4), (105, 'Storia', 5);

-- Esami 1: studenti della 5A e materie
SELECT S.Nome, E.Materia
FROM Studenti S
JOIN Esami E ON S.ID_Studente = E.ID_Studente
WHERE S.Classe = '5A';
-- Esami 2: ID esame > 102 e classi quarte                -> Maria | Storia | 4B
SELECT S.Nome, E.Materia, S.Classe
FROM Studenti S
JOIN Esami E ON S.ID_Studente = E.ID_Studente
WHERE E.ID_Esame > 102 AND S.Classe LIKE '4%';
-- Esami 3: Matematica o Fisica
SELECT S.Nome, E.Materia
FROM Studenti S
JOIN Esami E ON S.ID_Studente = E.ID_Studente
WHERE E.Materia = 'Matematica' OR E.Materia = 'Fisica';
-- Esami 4: condizione composta con ID dispari
SELECT S.Nome, E.Materia, S.Classe
FROM Studenti S
JOIN Esami E ON S.ID_Studente = E.ID_Studente
WHERE E.Materia IN ('Matematica', 'Fisica')
  AND S.Classe  IN ('5A', '4B')
  AND E.ID_Esame % 2 = 1;

-- Oltre l'algebra: numero di esami per studente (GROUP BY, COUNT, ORDER BY)
SELECT S.Nome, COUNT(*) AS NumEsami
FROM Studenti S
JOIN Esami E ON S.ID_Studente = E.ID_Studente
GROUP BY S.ID_Studente, S.Nome
ORDER BY NumEsami DESC, S.Nome;


-- =====================================================================
-- 5) ESERCIZI: Docenti/Corsi/Studenti (due join concatenati)
-- =====================================================================
DROP DATABASE IF EXISTS algebra_docenti;
CREATE DATABASE algebra_docenti;
USE algebra_docenti;

CREATE TABLE Docenti (
  ID_Docente   INT          PRIMARY KEY,
  Nome         VARCHAR(30)  NOT NULL,
  Dipartimento ENUM('Matematica', 'Fisica', 'Informatica') NOT NULL
);
CREATE TABLE Corsi (
  ID_Corso   CHAR(2)      PRIMARY KEY,
  Nome_Corso VARCHAR(40)  NOT NULL,
  ID_Docente INT          NOT NULL,
  FOREIGN KEY (ID_Docente) REFERENCES Docenti(ID_Docente)
);
CREATE TABLE Studenti (
  ID_Studente INT          PRIMARY KEY,
  Nome        VARCHAR(30)  NOT NULL,
  Classe      CHAR(2)      NOT NULL,
  ID_Corso    CHAR(2)      NOT NULL,
  FOREIGN KEY (ID_Corso) REFERENCES Corsi(ID_Corso)
);
INSERT INTO Docenti VALUES
  (1, 'Prof. Bianchi', 'Matematica'), (2, 'Prof. Rossi', 'Fisica'), (3, 'Prof. Verdi', 'Informatica');
INSERT INTO Corsi VALUES
  ('C1', 'Analisi 1', 1), ('C2', 'Fisica 1', 2), ('C3', 'Programmazione', 3), ('C4', 'Basi di Dati', 3);
INSERT INTO Studenti VALUES
  (1, 'Giulia', '4A', 'C2'), (2, 'Luca', '5B', 'C2'), (3, 'Elisa', '5A', 'C3'),
  (4, 'Marco', '5A', 'C4'), (5, 'Anna', '4B', 'C1');

-- Docenti 1: docenti e corsi che insegnano
SELECT D.Nome, C.Nome_Corso
FROM Docenti D
JOIN Corsi C ON D.ID_Docente = C.ID_Docente;
-- Docenti 2: studenti dei corsi del dipartimento di Fisica  -> Giulia, Luca
SELECT S.Nome
FROM Studenti S
JOIN Corsi   C ON S.ID_Corso   = C.ID_Corso
JOIN Docenti D ON C.ID_Docente = D.ID_Docente
WHERE D.Dipartimento = 'Fisica';
-- Docenti 3: studenti di quinta nei corsi di Informatica    -> Elisa, Marco
SELECT S.Nome, C.Nome_Corso
FROM Studenti S
JOIN Corsi   C ON S.ID_Corso   = C.ID_Corso
JOIN Docenti D ON C.ID_Docente = D.ID_Docente
WHERE S.Classe LIKE '5%' AND D.Dipartimento = 'Informatica';

-- Trappola: senza alias la colonna Nome e' ambigua
-- SELECT Nome FROM Studenti JOIN Corsi USING (ID_Corso) JOIN Docenti USING (ID_Docente);
-- ERROR 1052 (23000): Column 'Nome' in field list is ambiguous