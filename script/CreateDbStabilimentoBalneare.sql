-- Stabilimento balneare | PostgreSQL
-- Installazione in uno schema vuoto. Se necessario, eseguire separatamente
-- CREATE DATABASE StabilimentoBalneare;
-- e collegarsi al nuovo database prima di eseguire questo file.
--
-- Identificativi forniti dall'applicazione, come nel modello DB-MAIN.
-- Per le relazioni obbligatorie inserire prima la riga principale e poi
-- le righe collegate nella stessa transazione (BEGIN ... COMMIT).

BEGIN;

-- Anagrafiche e personale

CREATE TABLE CLIENTE (
    idCliente       NUMERIC(10)    NOT NULL,
    Nome            VARCHAR(80)    NOT NULL,
    Cognome         VARCHAR(80)    NOT NULL,
    Email           VARCHAR(254)   NOT NULL,
    NumeroTelefono  VARCHAR(25)    NOT NULL,
    CONSTRAINT ID_CLIENTE_ID PRIMARY KEY (idCliente)
);

CREATE TABLE DIPENDENTE (
    idDipendente   NUMERIC(10)    NOT NULL,
    Nome           VARCHAR(80)    NOT NULL,
    Cognome        VARCHAR(80)    NOT NULL,
    CodiceFiscale  VARCHAR(16)    NOT NULL,
    Ruolo          VARCHAR(15)    NOT NULL,
    CONSTRAINT ID_DIPENDENTE_ID PRIMARY KEY (idDipendente)
);

CREATE TABLE CONTRATTO (
    Inizio        DATE           NOT NULL,
    Fine          DATE           NOT NULL,
    Salario       NUMERIC(10, 2) NOT NULL,
    idContratto   NUMERIC(5)     NOT NULL,
    idDipendente  NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_CONTRATTO_ID PRIMARY KEY (idContratto),
    CONSTRAINT EQU_CONTR_DIPEN_FK FOREIGN KEY (idDipendente) REFERENCES DIPENDENTE (idDipendente)
);

CREATE TABLE TURNO (
    idDipendente  NUMERIC(10)    NOT NULL,
    Data          DATE           NOT NULL,
    OraInizio     TIME           NOT NULL,
    OraFine       TIME           NOT NULL,
    CONSTRAINT ID_TURNO_ID PRIMARY KEY (idDipendente, Data, OraInizio),
    CONSTRAINT EQU_TURNO_DIPEN FOREIGN KEY (idDipendente) REFERENCES DIPENDENTE (idDipendente)
);

-- Spiaggia, piscina e noleggi

CREATE TABLE OMBRELLONE (
    idOmbrellone          NUMERIC(10)    NOT NULL,
    Numero                NUMERIC(3)     NOT NULL,
    Tipologia             CHAR(8)        NOT NULL,
    NumeroMassimoLettini  NUMERIC(10)    NOT NULL,
    NumeroMassimoSedie    NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_OMBRELLONE_ID PRIMARY KEY (idOmbrellone)
);

CREATE TABLE PRENOTAZIONE (
    idPrenotazione  NUMERIC(10)    NOT NULL,
    DataInizio      DATE           NOT NULL,
    DataFine        DATE           NOT NULL,
    ImportoTotale   NUMERIC(10, 2) NOT NULL,
    Stato           CHAR(10)       NOT NULL,
    NumeroLettini   NUMERIC(10)    NOT NULL,
    NumeroSedie     NUMERIC(10)    NOT NULL,
    idCliente       NUMERIC(10)    NOT NULL,
    idOmbrellone    NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_PRENOTAZIONE_ID PRIMARY KEY (idPrenotazione),
    CONSTRAINT REF_PRENO_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente),
    CONSTRAINT REF_PRENO_OMBRE_FK FOREIGN KEY (idOmbrellone) REFERENCES OMBRELLONE (idOmbrellone)
);

CREATE TABLE INGRESSO_PISCINA (
    idIngresso      NUMERIC(15)    NOT NULL,
    Data            DATE           NOT NULL,
    OrarioIngresso  TIME           NOT NULL,
    OrarioUscita    TIME           NOT NULL,
    Prezzo          NUMERIC(10, 2) NOT NULL,
    idCliente       NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_INGRESSO_PISCINA_ID PRIMARY KEY (idIngresso),
    CONSTRAINT REF_INGRE_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE PEDALO_ (
    idPedalo  NUMERIC(10)    NOT NULL,
    Numero    NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_PEDALO__ID PRIMARY KEY (idPedalo)
);

CREATE TABLE NOLEGGIO_PEDALO_ (
    idNoleggio  NUMERIC(10)    NOT NULL,
    Data        DATE           NOT NULL,
    OraInizio   TIME           NOT NULL,
    OraFine     TIME           NOT NULL,
    Prezzo      NUMERIC(10, 2) NOT NULL,
    idCliente   NUMERIC(10)    NOT NULL,
    idPedalo    NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_NOLEGGIO_PEDALO__ID PRIMARY KEY (idNoleggio),
    CONSTRAINT REF_NOLEG_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente),
    CONSTRAINT REF_NOLEG_PEDAL_FK FOREIGN KEY (idPedalo) REFERENCES PEDALO_ (idPedalo)
);

-- Ristorazione

CREATE TABLE PIETANZA (
    idPietanza         NUMERIC(10)    NOT NULL,
    Nome               VARCHAR(80)    NOT NULL,
    Prezzo             NUMERIC(10, 2) NOT NULL,
    DataIngressoMenu   DATE           NOT NULL,
    DataUscitaMenu     DATE           NOT NULL,
    TipologiaPietanza  CHAR(1)        NOT NULL,
    CONSTRAINT ID_PIETANZA_ID PRIMARY KEY (idPietanza)
);

CREATE TABLE ORDINE (
    idOrdine         NUMERIC(10)    NOT NULL,
    Data             DATE           NOT NULL,
    ImportoTotale    NUMERIC(10, 2) NOT NULL,
    TipologiaOrdine  CHAR(1)        NOT NULL,
    idCliente        NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_ORDINE_ID PRIMARY KEY (idOrdine),
    CONSTRAINT REF_ORDIN_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE composto_da (
    idOrdine    NUMERIC(10)    NOT NULL,
    idPietanza  NUMERIC(10)    NOT NULL,
    Quantita    NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_composto_da_ID PRIMARY KEY (idPietanza, idOrdine),
    CONSTRAINT REF_compo_PIETA FOREIGN KEY (idPietanza) REFERENCES PIETANZA (idPietanza),
    CONSTRAINT EQU_compo_ORDIN_FK FOREIGN KEY (idOrdine) REFERENCES ORDINE (idOrdine)
);

-- Pagamenti

CREATE TABLE PAGAMENTO_ORDINE (
    idPagamentoRistorante  NUMERIC(100)   NOT NULL,
    idOrdine               NUMERIC(10)    NOT NULL,
    DataPagamento          DATE           NOT NULL,
    Importo                NUMERIC(10, 2) NOT NULL,
    MetodoPagamento        VARCHAR(15)    NOT NULL,
    idCliente              NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_PAGAMENTO_ORDINE_ID PRIMARY KEY (idPagamentoRistorante),
    CONSTRAINT SID_PAGAM_ORDIN_ID UNIQUE (idOrdine),
    CONSTRAINT SID_PAGAM_ORDIN_FK FOREIGN KEY (idOrdine) REFERENCES ORDINE (idOrdine),
    CONSTRAINT REF_PAGAM_CLIEN_2_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE PAGAMENTO_PEDALO (
    idPagamentoPedalo  NUMERIC(100)   NOT NULL,
    idNoleggio         NUMERIC(10)    NOT NULL,
    DataPagamento      DATE           NOT NULL,
    Importo            NUMERIC(10, 2) NOT NULL,
    MetodoPagamento    VARCHAR(15)    NOT NULL,
    idCliente          NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_PAGAMENTO_PEDALO_ID PRIMARY KEY (idPagamentoPedalo),
    CONSTRAINT SID_PAGAM_NOLEG_ID UNIQUE (idNoleggio),
    CONSTRAINT SID_PAGAM_NOLEG_FK FOREIGN KEY (idNoleggio) REFERENCES NOLEGGIO_PEDALO_ (idNoleggio),
    CONSTRAINT REF_PAGAM_CLIEN_1_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE PAGAMENTO_PISCINA (
    idPagamentoPiscina  NUMERIC(100)   NOT NULL,
    idIngresso          NUMERIC(15)    NOT NULL,
    DataPagamento       DATE           NOT NULL,
    Importo             NUMERIC(10, 2) NOT NULL,
    MetodoPagamento     VARCHAR(15)    NOT NULL,
    idCliente           NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_PAGAMENTO_PISCINA_ID PRIMARY KEY (idPagamentoPiscina),
    CONSTRAINT SID_PAGAM_INGRE_ID UNIQUE (idIngresso),
    CONSTRAINT SID_PAGAM_INGRE_FK FOREIGN KEY (idIngresso) REFERENCES INGRESSO_PISCINA (idIngresso),
    CONSTRAINT REF_PAGAM_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE PAGAMENTO_PRENOTAZIONE (
    idPagamentoPrenotazione  NUMERIC(100)   NOT NULL,
    idPrenotazione           NUMERIC(10)    NOT NULL,
    DataPagamento            DATE           NOT NULL,
    Importo                  NUMERIC(10, 2) NOT NULL,
    MetodoPagamento          VARCHAR(15)    NOT NULL,
    idCliente                NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_PAGAMENTO_PRENOTAZIONE_ID PRIMARY KEY (idPagamentoPrenotazione),
    CONSTRAINT SID_PAGAM_PRENO_ID UNIQUE (idPrenotazione),
    CONSTRAINT SID_PAGAM_PRENO_FK FOREIGN KEY (idPrenotazione) REFERENCES PRENOTAZIONE (idPrenotazione),
    CONSTRAINT EQU_PAGAM_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

-- Recensioni

CREATE TABLE RECENSIONE_ORDINE (
    idRecensioneRistorante  NUMERIC(10)    NOT NULL,
    idOrdine                NUMERIC(10)    NOT NULL,
    Voto                    NUMERIC(1)     NOT NULL,
    Commento                VARCHAR(500),
    dataRecensione          DATE           NOT NULL,
    idCliente               NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_RECENSIONE_ORDINE_ID PRIMARY KEY (idRecensioneRistorante),
    CONSTRAINT SID_RECEN_ORDIN_ID UNIQUE (idOrdine),
    CONSTRAINT SID_RECEN_ORDIN_FK FOREIGN KEY (idOrdine) REFERENCES ORDINE (idOrdine),
    CONSTRAINT REF_RECEN_CLIEN_3_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE RECENSIONE_PEDALO (
    idRecensionePedalo  NUMERIC(10)    NOT NULL,
    idNoleggio          NUMERIC(10)    NOT NULL,
    Voto                NUMERIC(1)     NOT NULL,
    Commento            VARCHAR(500),
    dataRecensione      DATE           NOT NULL,
    idCliente           NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_RECENSIONE_PEDALO_ID PRIMARY KEY (idRecensionePedalo),
    CONSTRAINT SID_RECEN_NOLEG_ID UNIQUE (idNoleggio),
    CONSTRAINT SID_RECEN_NOLEG_FK FOREIGN KEY (idNoleggio) REFERENCES NOLEGGIO_PEDALO_ (idNoleggio),
    CONSTRAINT REF_RECEN_CLIEN_2_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE RECENSIONE_PISCINA (
    idRecensionePiscina  NUMERIC(10)    NOT NULL,
    idIngresso           NUMERIC(15)    NOT NULL,
    Voto                 NUMERIC(1)     NOT NULL,
    Commento             VARCHAR(500),
    dataRecensione       DATE           NOT NULL,
    idCliente            NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_RECENSIONE_PISCINA_ID PRIMARY KEY (idRecensionePiscina),
    CONSTRAINT SID_RECEN_INGRE_ID UNIQUE (idIngresso),
    CONSTRAINT SID_RECEN_INGRE_FK FOREIGN KEY (idIngresso) REFERENCES INGRESSO_PISCINA (idIngresso),
    CONSTRAINT REF_RECEN_CLIEN_1_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

CREATE TABLE RECENSIONE_PRENOTAZIONE (
    idRecensionePrenotazione  NUMERIC(10)    NOT NULL,
    idPrenotazione            NUMERIC(10)    NOT NULL,
    Voto                      NUMERIC(1)     NOT NULL,
    Commento                  VARCHAR(500),
    dataRecensione            DATE           NOT NULL,
    idCliente                 NUMERIC(10)    NOT NULL,
    CONSTRAINT ID_RECENSIONE_PRENOTAZIONE_ID PRIMARY KEY (idRecensionePrenotazione),
    CONSTRAINT SID_RECEN_PRENO_ID UNIQUE (idPrenotazione),
    CONSTRAINT SID_RECEN_PRENO_FK FOREIGN KEY (idPrenotazione) REFERENCES PRENOTAZIONE (idPrenotazione),
    CONSTRAINT REF_RECEN_CLIEN_FK FOREIGN KEY (idCliente) REFERENCES CLIENTE (idCliente)
);

-- Indici sulle chiavi esterne senza un indice equivalente.
-- PRIMARY KEY e UNIQUE creano già i propri indici in PostgreSQL.
CREATE INDEX EQU_compo_ORDIN_IND ON composto_da (idOrdine);
CREATE INDEX EQU_CONTR_DIPEN_IND ON CONTRATTO (idDipendente);
CREATE INDEX REF_INGRE_CLIEN_IND ON INGRESSO_PISCINA (idCliente);
CREATE INDEX REF_NOLEG_CLIEN_IND ON NOLEGGIO_PEDALO_ (idCliente);
CREATE INDEX REF_NOLEG_PEDAL_IND ON NOLEGGIO_PEDALO_ (idPedalo);
CREATE INDEX REF_ORDIN_CLIEN_IND ON ORDINE (idCliente);
CREATE INDEX REF_PAGAM_CLIEN_2_IND ON PAGAMENTO_ORDINE (idCliente);
CREATE INDEX REF_PAGAM_CLIEN_1_IND ON PAGAMENTO_PEDALO (idCliente);
CREATE INDEX REF_PAGAM_CLIEN_IND ON PAGAMENTO_PISCINA (idCliente);
CREATE INDEX EQU_PAGAM_CLIEN_IND ON PAGAMENTO_PRENOTAZIONE (idCliente);
CREATE INDEX REF_PRENO_CLIEN_IND ON PRENOTAZIONE (idCliente);
CREATE INDEX REF_PRENO_OMBRE_IND ON PRENOTAZIONE (idOmbrellone);
CREATE INDEX REF_RECEN_CLIEN_3_IND ON RECENSIONE_ORDINE (idCliente);
CREATE INDEX REF_RECEN_CLIEN_2_IND ON RECENSIONE_PEDALO (idCliente);
CREATE INDEX REF_RECEN_CLIEN_1_IND ON RECENSIONE_PISCINA (idCliente);
CREATE INDEX REF_RECEN_CLIEN_IND ON RECENSIONE_PRENOTAZIONE (idCliente);

-- Partecipazione obbligatoria ai pagamenti
-- UNIQUE sul servizio pagato consente al massimo un pagamento.
-- La chiave esterna inversa ne richiede almeno uno al COMMIT.
-- Il cliente pagante può essere diverso dal titolare del servizio.

ALTER TABLE PRENOTAZIONE
    ADD CONSTRAINT fk_prenotazione_pagamento
    FOREIGN KEY (idPrenotazione) REFERENCES PAGAMENTO_PRENOTAZIONE (idPrenotazione)
    DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE INGRESSO_PISCINA
    ADD CONSTRAINT fk_piscina_pagamento
    FOREIGN KEY (idIngresso) REFERENCES PAGAMENTO_PISCINA (idIngresso)
    DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE NOLEGGIO_PEDALO_
    ADD CONSTRAINT fk_pedalo_pagamento
    FOREIGN KEY (idNoleggio) REFERENCES PAGAMENTO_PEDALO (idNoleggio)
    DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE ORDINE
    ADD CONSTRAINT fk_ordine_pagamento
    FOREIGN KEY (idOrdine) REFERENCES PAGAMENTO_ORDINE (idOrdine)
    DEFERRABLE INITIALLY DEFERRED;

COMMIT;
