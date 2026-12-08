# Cas de test · Panier ArtiShop

Règles de Nadia (PO) : quantité de 1 au stock (tajine de Safi : 250 MAD, stock 12) ; livraison selon la ville (Rabat 35 MAD), offerte dès 1 000 MAD après remise ; RAMADAN20 retire 20 %.

| ID | Objectif / Description | Données | Résultat attendu |
| --- | --- | --- | --- |
| TC01 | Quantité, limite basse invalide | quantité 0 | erreur |
| TC02 | Quantité, limite basse valide | quantité 1 | accepté |
| TC03 | Quantité, limite haute valide | quantité 12 | accepté |
| TC04 | Quantité, limite haute invalide | quantité 13 | stock insuffisant |
| TC05 | Livraison payante sous 1 000 MAD | 2 tajines à 250, Rabat | 535 MAD |
| TC06 | Livraison offerte dès 1000 MAD | 4 tajines à 250, Rabat | 1 000 MAD |
| TC07 | RAMADAN20 appliqué une seule fois | 2 tajines, Rabat, RAMADAN20 x2 | 435 MAD |
