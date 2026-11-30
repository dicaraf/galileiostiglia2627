--Gioco         (_CodGioco_, Titolo, Produttore, Genere, GiocatoriPerSquadra)
--
--Giocatore     (_Nickname_, Email, Nome, Cognome, DataNascita, Citta)
--
--Squadra       (_NomeSquadra_, Tag, DataFondazione, LogoURL)
--
--Appartenenza  (_FKNicknameGiocatore_, _FKNomeSquadra_,
--               _DataIngresso_, DataUscita, Ruolo, Capitano)
--
--Torneo        (_CodTorneo_, Nome, DataInizio, DataFine, MaxSquadre,
--               QuotaIscrizione, Montepremi,
--               FKCodGioco)
--
--Iscrizione    (_FKNomeSquadra_, _FKCodTorneo_,
--               DataIscrizione, QuotaPagata, PosizioneFinale)
--
--Partita       (_IdPartita_, DataOra, Fase, Stato, PunteggioA, PunteggioB,
--               FKCodTorneo,
--               FKSquadraA,
--               FKSquadraB)
--
--Statistica    (_FKNicknameGiocatore_, _FKIdPartita_,
--               Uccisioni, Morti, Assist, MVP)

CREATE TABLE Gioco (
    CodGioco             VARCHAR(10)  PRIMARY KEY,
    Titolo               VARCHAR(100) NOT NULL,
    Produttore           VARCHAR(100),
    Genere               VARCHAR(20)  NOT NULL CHECK (Genere IN ('sparatutto','sportivo','picchiaduro','strategia','corse')),
    GiocatoriPerSquadra  TINYINT      NOT NULL CHECK (GiocatoriPerSquadra BETWEEN 1 AND 11),
);

CREATE TABLE Giocatore (
    Nickname     VARCHAR(30)  PRIMARY KEY,
    Email        VARCHAR(100) NOT NULL UNIQUE,
    Nome         VARCHAR(50)  NOT NULL,
    Cognome      VARCHAR(50)  NOT NULL,
    DataNascita  DATE         NOT NULL,
    Citta        VARCHAR(50)
);

CREATE TABLE Squadra (
    NomeSquadra     VARCHAR(50)  PRIMARY KEY,
    Tag             VARCHAR(4)   NOT NULL UNIQUE,
    DataFondazione  DATE         NOT NULL,
    LogoURL         VARCHAR(255)
);

CREATE TABLE Appartenenza (
    Nickname      VARCHAR(30) NOT NULL,
    NomeSquadra   VARCHAR(50) NOT NULL,
    DataIngresso  DATE        NOT NULL,
    DataUscita    DATE                ,
    Ruolo         VARCHAR(10) NOT NULL CHECK (Ruolo IN ('titolare','riserva')),
    Capitano      BOOLEAN     NOT NULL DEFAULT FALSE,
    PRIMARY KEY (Nickname, NomeSquadra, DataIngresso),
    FOREIGN KEY (Nickname)    REFERENCES Giocatore(Nickname),
    FOREIGN KEY (NomeSquadra) REFERENCES Squadra(NomeSquadra),
    CONSTRAINT uscita CHECK (DataUscita IS NULL OR DataUscita >= DataIngresso)
);

CREATE TABLE Torneo (
    CodTorneo        VARCHAR(10)  PRIMARY KEY,
    Nome             VARCHAR(100) NOT NULL,
    DataInizio       DATE         NOT NULL,
    DataFine         DATE         NOT NULL,
    MaxSquadre       SMALLINT     NOT NULL CHECK (MaxSquadre >= 2),
    QuotaIscrizione  DECIMAL(6,2) NOT NULL DEFAULT 0 CHECK (QuotaIscrizione >= 0),
    Montepremi       DECIMAL(8,2) NOT NULL DEFAULT 0 CHECK (Montepremi >= 0),
    CodGioco         VARCHAR(10)  NOT NULL,
    FOREIGN KEY (CodGioco) REFERENCES Gioco(CodGioco),
    CONSTRAINT fine CHECK (DataFine >= DataInizio)
);

CREATE TABLE Iscrizione (
    NomeSquadra      VARCHAR(50) NOT NULL,
    CodTorneo        VARCHAR(10) NOT NULL,
    DataIscrizione   DATE        NOT NULL,
    QuotaPagata      BOOLEAN     NOT NULL DEFAULT FALSE,
    PosizioneFinale  SMALLINT DEFAULT 0 CHECK (PosizioneFinale >= 0),
    PRIMARY KEY (NomeSquadra, CodTorneo),
    UNIQUE (CodTorneo, PosizioneFinale),
    FOREIGN KEY (NomeSquadra) REFERENCES Squadra(NomeSquadra),
    FOREIGN KEY (CodTorneo)   REFERENCES Torneo(CodTorneo)
);

CREATE TABLE Partita (
    IdPartita   INT          AUTO_INCREMENT PRIMARY KEY,
    CodTorneo   VARCHAR(10)  NOT NULL,
    DataOra     DATETIME     NOT NULL,
    Fase        VARCHAR(12)  NOT NULL,
    SquadraA    VARCHAR(50)  NOT NULL,
    SquadraB    VARCHAR(50)  NOT NULL,
    PunteggioA  SMALLINT,
    PunteggioB  SMALLINT,
    Stato       VARCHAR(12)  NOT NULL DEFAULT 'programmata',
    -- le due squadre devono essere iscritte al torneo della partita
    FOREIGN KEY (SquadraA, CodTorneo) REFERENCES Iscrizione(NomeSquadra, CodTorneo),
    FOREIGN KEY (SquadraB, CodTorneo) REFERENCES Iscrizione(NomeSquadra, CodTorneo),
    CONSTRAINT chk_squadre   CHECK (SquadraA <> SquadraB)
);

CREATE TABLE Statistica (
    Nickname   VARCHAR(30) NOT NULL,
    IdPartita  INT         NOT NULL,
    Uccisioni  SMALLINT    NOT NULL DEFAULT 0,
    Morti      SMALLINT    NOT NULL DEFAULT 0,
    Assist     SMALLINT    NOT NULL DEFAULT 0,
    MVP        BOOLEAN     NOT NULL DEFAULT FALSE,
    PRIMARY KEY (Nickname, IdPartita),
    FOREIGN KEY (Nickname)  REFERENCES Giocatore(Nickname),
    FOREIGN KEY (IdPartita) REFERENCES Partita(IdPartita)
);