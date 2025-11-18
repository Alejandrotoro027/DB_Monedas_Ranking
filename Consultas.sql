USE Monedas;
GO

WITH 

Paso1_CantidadPaises AS (
    SELECT 
        IdMoneda, 
        COUNT(Id) AS TotalPaises
    FROM Pais
    GROUP BY IdMoneda
),

Paso2y3_UltimoCambio AS (
    SELECT 
        IdMoneda, 
        Fecha AS UltimaFecha, 
        Cambio AS UltimoValor,
        ROW_NUMBER() OVER(PARTITION BY IdMoneda ORDER BY Fecha DESC) as rn
    FROM CambioMoneda
),

Paso4_Promedio AS (
    SELECT 
        IdMoneda,
        AVG(Cambio) AS Promedio30Dias
    FROM CambioMoneda
    WHERE Fecha >= DATEADD(DAY, -30, (SELECT MAX(Fecha) FROM CambioMoneda))
    GROUP BY IdMoneda
)

SELECT 
    m.Id,
    m.Moneda,
    m.Sigla,
    
    ISNULL(p1.TotalPaises, 0) AS TotalPaises,

    p23.UltimaFecha,

    p23.UltimoValor AS UltimoCambio,

    p4.Promedio30Dias,

    'Estable' AS Volatilidad,

    RANK() OVER(ORDER BY ISNULL(p1.TotalPaises, 0) DESC) AS RankingUso

FROM Moneda m

LEFT JOIN Paso1_CantidadPaises p1 ON m.Id = p1.IdMoneda
LEFT JOIN Paso2y3_UltimoCambio p23 ON m.Id = p23.IdMoneda AND p23.rn = 1
LEFT JOIN Paso4_Promedio p4 ON m.Id = p4.IdMoneda

ORDER BY RankingUso ASC, m.Moneda ASC;