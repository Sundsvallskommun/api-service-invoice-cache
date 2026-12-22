DROP schema if exists raindance;

CREATE schema raindance;

-- raindance.inkasso definition
CREATE TABLE raindance.inkasso (
                                   RPNR int not null,
                                   BLOPNR int not null,
                                   BEABEL1 decimal(15,2) null,
                                   BEADAT datetime not null,
                                   BEATYP varchar(6) not null,
                                   FR smallint not null
);

-- raindance.inkassotransaktion definition
CREATE TABLE raindance.inkassotransaktion (
                                              FR smallint not null,
                                              BEADAT datetime not null,
                                              BLOPNR int not null,
                                              BEASUM1 decimal(15,2) null,
                                              SBNR int null,
                                              BEARPNR int null,
                                              BEATYP varchar(6) not null
);

-- raindance.kund definition
CREATE TABLE raindance.kund (
    -- id mediumtext default null,
                                KUNDID_TEXT varchar(40) null,
                                KUNDID varchar(16) not null,
                                ORGNR varchar(40) null,
                                NAMN2 varchar(40) null,
                                ADR2 varchar(40) null,
                                ORT varchar(40) null
);

-- raindance.kundfaktura definition
CREATE TABLE raindance.kundfaktura (
    -- id mediumtext default null,
                                       NR numeric(15, 0) not null,
                                       KUNDID varchar(16) null,
                                       KUNDRTYP varchar(2) not null,
                                       BELOPP_SEK numeric(15,2) null,
                                       BETALT_SEK numeric(15,2) null,
                                       MOMS_VAL numeric(15,2) null,
                                       FAKTURADATUM datetime null,
                                       FORFALLODATUM datetime null,
                                       OCRNR varchar(40) null,
                                       VREF varchar(40) null,
                                       TAB_BEHÄND varchar(4) null,
                                       FAKTSTATUS varchar(4) null,
                                       KRAVNIVA numeric(1,0) null,
                                       BETPAMDATUM datetime null,
                                       UTSKRDATUM datetime null,
                                       FAKTSTATUS2 varchar(4) null

);

-- raindance.kund_r2 definition (corresponds to R2_DIM_KUND)
CREATE TABLE raindance.kund_r2 (
                                   KUNDID varchar(255) not null,
                                   KUNDID_TEXT varchar(255) null,
                                   NAMN2 varchar(255) null,
                                   ADR1 varchar(255) null,
                                   ADR2 varchar(255) null,
                                   ORT varchar(30) null
);

-- raindance.kundfaktura_r2 definition (corresponds to R2_FAKTA_KUNDFAKT)
CREATE TABLE raindance.kundfaktura_r2 (
                                          NR bigint not null,
                                          KUNDID varchar(255) null,
                                          KUNDID_TEXT varchar(255) null,
                                          ORGNR varchar(255) null,
                                          KUNDRTYP varchar(20) not null,
                                          BELOPP_SEK float null,
                                          BETALT_SEK float null,
                                          MOMS_VAL float null,
                                          FAKTURADATUM date null,
                                          FORFALLODATUM date null,
                                          OCRNR varchar(255) null,
                                          VREF varchar(255) null,
                                          FAKTSTATUS varchar(255) null,
                                          KRAVNIVA int null,
                                          BETPAMDATUM date null,
                                          UTSKRIFTSDATUM date null,
                                          RESKONTRA varchar(2) null
);

-- raindance.kundbokdet_r2 definition (corresponds to R2_FAKTA_KUNDBOKDET, only the columns the query uses)
CREATE TABLE raindance.kundbokdet_r2 (
                                         NR bigint not null,
                                         BOKTYP varchar(255) null
);

-- Insert data
INSERT INTO raindance.inkasso (RPNR,BLOPNR,BEABEL1,BEADAT,BEATYP,FR) VALUES
    (1553626810, 165, 430.00, '2013-02-01 00:00:00.0', 'BP2', 300);

INSERT INTO raindance.inkassotransaktion (FR,BEADAT,BLOPNR,BEASUM1,SBNR,BEARPNR,BEATYP) VALUES
    (300, '2022-08-18 00:00:00.0' ,156, 240.00, 65245, 1553626810, 'BP2');

INSERT INTO raindance.kund (KUNDID_TEXT,KUNDID,ORGNR,NAMN2,ADR2,ORT) VALUES
    ('Janne Jannesson', '9512245030', '5591628135', 'c/o Kalle', N'Vägen 5 A LGH 1111',          '123 45 SUNDSVALL'),
    ('Kalle Kallesson', '9512245031', '5591628136', '',          N'Ankeborgsvägen 5 B LGH 1111', '987 62 ANKEBORG'),
    ('Jalle Jallesson', '9512245032', '5591628137', NULL,        N'Ankeborgsv 1A',               '987 52 ANKEBORG'),
    ('Janne Jannesson', '9512245030', '5591628135', 'c/o Kalle', N'Vägen 5 A LGH 1111',          '123 45 SUNDSVALL');

INSERT INTO raindance.kundfaktura (NR, KUNDID, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, TAB_BEHÄND, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRDATUM, FAKTSTATUS2) VALUES
    ('504013',   '9512245030', 'AV',   250.00,     0.00,   '0.00', dateadd(month, -12, getdate()), dateadd(month, -10, getdate()), '45673456', 'Something Utbildning', '',     'DEF',  2, dateadd(month, -9, getdate()), dateadd(month, -12, getdate()), 'U'),
    ('53626897', '9512245031', 'BO',  1500.00, -1500.00,   '0.00', dateadd(month, -12, getdate()), dateadd(month, -10, getdate()), '34563457', 'Something Else',       'JUST', 'KLAR', 0, '1799-12-31 00:00:00.000',          dateadd(month, -12, getdate()), 'U'),
    ('53626898', '9512245031', 'BO',  1500.00,  -740.00,   '0.00', dateadd(month, -12, getdate()), dateadd(month, -10, getdate()), '34563458', 'Something Else',       'DELB', 'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -12, getdate()), 'U'),
    ('53626899', '9512245031', 'BO',  1500.00, -1600.00,   '0.00', dateadd(month, -12, getdate()), dateadd(month, -10, getdate()), '34563459', '',                     N'ÖVER', 'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -12, getdate()), 'U'),
    ('53626800', '9512245031', 'BO',  1500.00,     0.00, '300.00', dateadd(month, -12, getdate()), dateadd(month, -10, getdate()), '34563460', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -12, getdate()), 'U'),
    ('53626801', '9512245031', 'BO',  1500.00,     0.00, '300.00', dateadd(month, -12, getdate()), dateadd(month, -10, getdate()), '34563461', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -12, getdate()), 'U'),
    ('53626802', '9512245031', 'BO', -1500.00,  1500.00, '300.00', dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '34563462', 'Something Else',       '',     'KLAR', 0, '1799-12-31 00:00:00.000',          dateadd(month, -11, getdate()), 'U'),
    ('53626803', '9512245031', 'BO', -1500.00,     0.00, '300.00', dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '34563463', 'Something Else',       '',     '',     0, '1799-12-31 00:00:00.000',          dateadd(month, -11, getdate()), 'U'),
    ('53626804', '9512245031', 'BO',  1500.00,     0.00, '300.00', dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '34563464', '',                     '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -11, getdate()), 'U'),
    ('53626805', '9512245031', 'BO',  1500.00,     0.00,   '0.00', dateadd(month, -10, getdate()), dateadd(month, -10, getdate()), '34563465', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -10, getdate()), 'U'),
    ('53626806', '9512245031', 'BO',  1500.00,     0.00,   '0.00', dateadd(month, -10, getdate()), dateadd(month, -10, getdate()), '34563466', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -10, getdate()), 'U'),
    ('53626807', '9512245031', 'BO',  1500.00,     0.00,   '0.00', dateadd(month, -10, getdate()), dateadd(month, -10, getdate()), '34563467', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -10, getdate()), 'U'),
    ('53626808', '9512245031', 'BO',  1500.00,     0.00,   '0.00', dateadd(month, -10, getdate()), dateadd(month, -10, getdate()), '34563468', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -10, getdate()), 'U'),
    ('53626809', '9512245031', 'BO',  1500.00,     0.00,   '0.00', dateadd(month, -9, getdate()),  dateadd(month, -10, getdate()), '34563469', 'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -9, getdate()),  'U'),
    ('53626810', '9512245032', 'KA',  1500.00,     0.00,   '0.00', dateadd(month, -12, getdate()), dateadd(month, -11, getdate()), '',         'Something Else',       '',     'DEF',  0, '1799-12-31 00:00:00.000',          dateadd(month, -12, getdate()), 'U');

-- R2 data: a private person with a 12-digit personal identity number (with century)
INSERT INTO raindance.kund_r2 (KUNDID, KUNDID_TEXT, NAMN2, ADR1, ADR2, ORT) VALUES
    ('R2KUND01', N'Rut Tvåsson', 'c/o Test', N'Tvåvägen 2', '852 30', 'SUNDSVALL');

INSERT INTO raindance.kundfaktura_r2 (NR, KUNDID, KUNDID_TEXT, ORGNR, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRIFTSDATUM, RESKONTRA) VALUES
    -- Paid
    (70000001, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00, -500.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000001', 'R2 betald',         'SETTLED',        0, '1799-12-31', '1799-12-31', 'KR'),
    -- Partly paid
    (70000002, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00, -200.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000002', 'R2 delvis betald',  'PARTLY_SETTLED', 0, '1799-12-31', '1799-12-31', 'KR'),
    -- Overpaid: R2 marks it PARTLY_SETTLED, but the amounts show it is overpaid
    (70000003, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00, -600.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000003', 'R2 överbetald',     'PARTLY_SETTLED', 0, '1799-12-31', '1799-12-31', 'KR'),
    -- Unpaid
    (70000004, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00,    0.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000004', 'R2 obetald',        'DEFINITIVE',     0, '1799-12-31', '1799-12-31', 'KR'),
    -- Canceled: translated to MAK and shown as void
    (70000005, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00,    0.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000005', 'R2 makulerad',      'CANCELLED',      0, '1799-12-31', '1799-12-31', 'KR'),
    -- Preliminary: translated to PREL and filtered out
    (70000006, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00,    0.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000006', 'R2 preliminär',     'PRELIMINARY',    0, '1799-12-31', '1799-12-31', 'KR'),
    -- Protected identity: excluded by customer type
    (70000007, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'A6', 500.00,    0.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000007', 'R2 adresskydd',     'DEFINITIVE',     0, '1799-12-31', '1799-12-31', 'KR');

-- RK copy of R2 invoice 70000001
-- The query must skip it, use the status from R2 and keep RK's customer id in the file name.
INSERT INTO raindance.kund (KUNDID_TEXT, KUNDID, ORGNR, NAMN2, ADR2, ORT) VALUES
    (N'Rut Tvåsson', 'RKKUND01', '9001011234', 'c/o Test', N'Tvåvägen 2', '852 30 SUNDSVALL');

INSERT INTO raindance.kundfaktura (NR, KUNDID, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, TAB_BEHÄND, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRDATUM, FAKTSTATUS2) VALUES
    ('70000001', 'RKKUND01', 'MM', 500.00, 0.00, '0.00', dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000001', 'R2 betald', '', 'DEF', 0, '1799-12-31 00:00:00.000', dateadd(month, -11, getdate()), 'U');

-- Unrelated RK invoice with the same number as R2 invoice 70000004 (other customer, other OCR).
-- R2 invoice 70000004 must keep its own customer id in the file name.
INSERT INTO raindance.kund (KUNDID_TEXT, KUNDID, ORGNR, NAMN2, ADR2, ORT) VALUES
    ('Other Customer', 'RKKUND02', '5591628138', '', N'Annanvägen 1', '123 45 SUNDSVALL');

INSERT INTO raindance.kundfaktura (NR, KUNDID, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, TAB_BEHÄND, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRDATUM, FAKTSTATUS2) VALUES
    ('70000004', 'RKKUND02', 'BO', 300.00, 0.00, '0.00', dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '99990004', 'Other invoice', '', 'DEF', 0, '1799-12-31 00:00:00.000', dateadd(month, -11, getdate()), 'U');

-- R2 invoice 70000001 went to debt collection in RK before it was copied, and is paid in R2.
-- It must show as paid, not as gone to debt collection.
INSERT INTO raindance.inkasso (RPNR, BLOPNR, BEABEL1, BEADAT, BEATYP, FR) VALUES
    (1570000001, 170, 500.00, dateadd(month, -10, getdate()), 'BP2', 300);

-- R2 invoice with a status code the query doesn't know: shown as UNKNOWN instead of UNPAID.
INSERT INTO raindance.kundfaktura_r2 (NR, KUNDID, KUNDID_TEXT, ORGNR, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRIFTSDATUM, RESKONTRA) VALUES
    (70000008, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00, 0.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000008', 'R2 unknown status', 'SOME_NEW_STATUS', 0, '1799-12-31', '1799-12-31', 'KR');

-- R2 invoice for a foreign customer whose 12-character number ends with Rut's personal identity number.
-- It must not be shortened to 10 digits, otherwise it would show up when searching for Rut.
INSERT INTO raindance.kund_r2 (KUNDID, KUNDID_TEXT, NAMN2, ADR1, ADR2, ORT) VALUES
    ('R2KUND02', 'Foreign Customer', NULL, 'Street 1', '00-001', 'WARSZAWA');

INSERT INTO raindance.kundfaktura_r2 (NR, KUNDID, KUNDID_TEXT, ORGNR, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRIFTSDATUM, RESKONTRA) VALUES
    (70000009, 'R2KUND02', 'Foreign Customer', 'PL9001011234', 'MM', 500.00, 0.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000009', 'R2 foreign customer', 'DEFINITIVE', 0, '1799-12-31', '1799-12-31', 'KR');

-- Written-off R2 invoice: status SETTLED and a WRITE_OFF booking. Shown as unpaid, like RK's AVSK,
-- even though the paid amount covers the invoice.
INSERT INTO raindance.kundfaktura_r2 (NR, KUNDID, KUNDID_TEXT, ORGNR, KUNDRTYP, BELOPP_SEK, BETALT_SEK, MOMS_VAL, FAKTURADATUM, FORFALLODATUM, OCRNR, VREF, FAKTSTATUS, KRAVNIVA, BETPAMDATUM, UTSKRIFTSDATUM, RESKONTRA) VALUES
    (70000010, 'R2KUND01', N'Rut Tvåsson', '199001011234', 'MM', 500.00, -500.00, 0.00, dateadd(month, -11, getdate()), dateadd(month, -10, getdate()), '70000010', 'R2 written off', 'SETTLED', 0, '1799-12-31', '1799-12-31', 'KR');

-- Bookings: only WRITE_OFF marks an invoice as written off
INSERT INTO raindance.kundbokdet_r2 (NR, BOKTYP) VALUES
    (70000010, 'WRITE_OFF'),
    (70000001, 'AUTOMATIC_PAYMENT');
