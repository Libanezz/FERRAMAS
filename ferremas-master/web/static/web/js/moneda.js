document.addEventListener("DOMContentLoaded", () => {
  const selector = document.getElementById("selector-moneda");
  const precios = document.querySelectorAll(".price");
  const subtotalEl = document.querySelector(".subtotal");
  const envioEl = document.querySelector(".envio");
  const totalEl = document.querySelector(".total");
  let tasas = { CLP: 1 };
  const TASA_USD_FIJA = 950;

  // Cargar tasas desde la API
  fetch("https://mindicador.cl/api")
    .then(resp => resp.json())
    .then(data => {
      tasas.USD = data.dolar.valor;
      tasas.EUR = data.euro.valor;
      aplicarCambio(selector.value);
    })
    .catch(err => {
      console.error("Error al obtener tasas:", err);
      // Tasas de respaldo si falla la API
      tasas.USD = TASA_USD_FIJA;
      tasas.EUR = 980;
      aplicarCambio(selector.value);
    });

  selector.addEventListener("change", () => aplicarCambio(selector.value));

  function aplicarCambio(moneda) {
    precios.forEach(el => {
      const base = parseFloat(el.dataset.amount);
      if (!isNaN(base)) {
        let conv = base;
        if (moneda !== "CLP") {
          conv = base / tasas[moneda];
        }
        el.textContent = `${conv.toFixed(2)} ${moneda}`;
      }
    });
    if (subtotalEl) {
      const baseSubtotal = parseFloat(subtotalEl.dataset.amount);
      if (!isNaN(baseSubtotal)) {
        let convSubtotal = baseSubtotal;
        if (moneda !== "CLP") {
          convSubtotal = baseSubtotal / tasas[moneda];
        }
        subtotalEl.textContent = `${convSubtotal.toFixed(2)} ${moneda}`;
      }
    }
    if (envioEl) {
      const baseEnvio = parseFloat(envioEl.dataset.amount);
      if (!isNaN(baseEnvio)) {
        let convEnvio = baseEnvio;
        if (moneda !== "CLP") {
          convEnvio = baseEnvio / tasas[moneda];
        }
        envioEl.textContent = `${convEnvio.toFixed(2)} ${moneda}`;
      }
    }
    if (totalEl) {
      const baseTotal = parseFloat(totalEl.dataset.amount);
      if (!isNaN(baseTotal)) {
        let convTotal = baseTotal;
        if (moneda !== "CLP") {
          convTotal = baseTotal / tasas[moneda];
        }
        totalEl.textContent = `${convTotal.toFixed(2)} ${moneda}`;
      }
    }
  }
});
