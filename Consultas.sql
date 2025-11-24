-- 1. Verificar que las 4 monedas existen
SELECT * FROM Moneda;

-- 2. Verificar que se crearon los registros de cambio (deberían ser aprox 60 por moneda)
SELECT m.Sigla, COUNT(*) as Dias_Registrados, MIN(cm.Fecha) as Desde, MAX(cm.Fecha) as Hasta
FROM CambioMoneda cm
JOIN Moneda m ON cm.IdMoneda = m.Id
GROUP BY m.Sigla;

-- 3. Ver los datos simulados
SELECT m.Moneda, cm.Fecha, cm.Cambio 
FROM CambioMoneda cm
JOIN Moneda m ON cm.IdMoneda = m.Id
ORDER BY m.Sigla, cm.Fecha DESC
LIMIT 20;