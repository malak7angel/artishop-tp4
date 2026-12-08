const { expect } = require("chai");
const sinon = require("sinon");
const { passerCommande } = require("../../src/commande");

describe("Commande – paiement simulé (stub)", () => {
  afterEach(() => {
    sinon.restore();
  });

  it("valide la commande (PAYEE) et débite 535 MAD si le paiement est accepté", async () => {
    const lignes = [{ price: 250, quantity: 2 }];
    const paiement = {
      debiter: sinon.stub().resolves({ ok: true, id: "TX-1" })
    };

    const cmd = await passerCommande(lignes, { ville: "Rabat", codes: [] }, paiement);

    expect(paiement.debiter.calledOnceWith(535)).to.be.true;
    expect(cmd.statut).to.equal("PAYEE");
  });

  it("marque la commande REFUSEE si le paiement est refusé", async () => {
    const lignes = [{ price: 250, quantity: 2 }];
    const paiement = {
      debiter: sinon.stub().resolves({ ok: false })
    };

    const cmd = await passerCommande(lignes, { ville: "Rabat", codes: [] }, paiement);

    expect(paiement.debiter.calledOnceWith(535)).to.be.true;
    expect(cmd.statut).to.equal("REFUSEE");
  });
});
