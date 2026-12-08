const { expect } = require("chai");
const { verifierQuantite, calculerTotal } = require("../../src/panier");

describe("Panier – règles métier (TC01 à TC07)", () => {
  let tajine;

  beforeEach(() => {
    tajine = { price: 250, quantity: 1 };
  });

  it("applique RAMADAN20 (−20 %)", () => {
    const lignes = [{ ...tajine, quantity: 2 }];
    const total = calculerTotal(lignes, { ville: "Rabat", codes: ["RAMADAN20"] });
    expect(total).to.equal(435);
  });

  it("TC01 – rejette la quantité 0 (limite basse invalide)", () => {
    expect(() => verifierQuantite(0, 12)).to.throw();
  });

  it("TC02 – accepte la quantité 1 (limite basse valide)", () => {
    expect(() => verifierQuantite(1, 12)).to.not.throw();
  });

  it("TC03 – accepte la quantité 12 (limite haute valide)", () => {
    expect(() => verifierQuantite(12, 12)).to.not.throw();
  });

  it("TC04 – rejette la quantité 13 (stock insuffisant)", () => {
    expect(() => verifierQuantite(13, 12)).to.throw(/stock insuffisant/i);
  });

  it("TC05 – applique la livraison payante (35 MAD à Rabat) sous 1 000 MAD", () => {
    const lignes = [{ ...tajine, quantity: 2 }];
    const total = calculerTotal(lignes, { ville: "Rabat", codes: [] });
    expect(total).to.equal(535);
  });

  it("TC06 – offre la livraison dès 1 000 MAD", () => {
    const lignes = [{ ...tajine, quantity: 4 }];
    const total = calculerTotal(lignes, { ville: "Rabat", codes: [] });
    expect(total).to.equal(1000);
  });

  it("TC07 – applique RAMADAN20 une seule fois même saisi deux fois", () => {
    const lignes = [{ ...tajine, quantity: 2 }];
    const total = calculerTotal(lignes, { ville: "Rabat", codes: ["RAMADAN20", "RAMADAN20"] });
    expect(total).to.equal(435);
  });
});
