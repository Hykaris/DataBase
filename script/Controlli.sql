-- Eseguire dopo il caricamento dei dati. Ogni riga segnala una regola violata.
-- La query non impedisce il salvataggio dei dati.
SELECT 'Ordine senza pietanze' AS problema, o.idOrdine AS id
FROM ORDINE o
WHERE NOT EXISTS (
    SELECT 1 FROM composto_da c WHERE c.idOrdine = o.idOrdine
)
UNION ALL
SELECT 'Dipendente senza contratto', d.idDipendente
FROM DIPENDENTE d
WHERE NOT EXISTS (
    SELECT 1 FROM CONTRATTO c WHERE c.idDipendente = d.idDipendente
)
UNION ALL
SELECT 'Dipendente senza turno', d.idDipendente
FROM DIPENDENTE d
WHERE NOT EXISTS (
    SELECT 1 FROM TURNO t WHERE t.idDipendente = d.idDipendente
)
UNION ALL
SELECT 'Cliente senza pagamenti di prenotazioni', c.idCliente
FROM CLIENTE c
WHERE NOT EXISTS (
    SELECT 1 FROM PAGAMENTO_PRENOTAZIONE p WHERE p.idCliente = c.idCliente
);
