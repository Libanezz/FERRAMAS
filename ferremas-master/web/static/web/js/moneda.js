document.addEventListener("DOMContentLoaded", () => {
  const selector = document.getElementById("selector-moneda");
  const precios = document.querySelectorAll(".price");
  const subtotalEl = document.querySelector(".subtotal");
  const envioEl = document.querySelector(".envio");
  const totalEl = document.querySelector(".total");
  let tasas = { CLP: 1, USD: 950, EUR: 980 };
  const TASA_USD_FIJA = 950;

  // Cargar tasas desde la API
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 2500);
  fetch("https://mindicador.cl/api", { signal: controller.signal })
    .then(resp => resp.json())
    .then(data => {
      clearTimeout(timeout);
      tasas.USD = data.dolar.valor;
      tasas.EUR = data.euro.valor;
      aplicarCambio(selector.value);
    })
    .catch(err => {
      // Tasas de respaldo si falla la API
      tasas.USD = TASA_USD_FIJA;
      tasas.EUR = 980;
      aplicarCambio(selector.value);
    });

  selector.addEventListener("change", () => aplicarCambio(selector.value));

  function aplicarCambio(moneda) {
    const monedaPersistida = localStorage.getItem("moneda");
    if (monedaPersistida && monedaPersistida !== selector.value) {
      selector.value = monedaPersistida;
    }
    precios.forEach(el => {
      const base = parseFloat(el.dataset.base ?? el.dataset.amount);
      if (!isNaN(base)) {
        if (moneda === "CLP" && el.dataset.original !== undefined) {
          el.textContent = el.dataset.original;
          return;
        }
        if (el.dataset.original === undefined) {
          el.dataset.original = el.textContent;
        }
        let conv = base;
        if (moneda !== "CLP") {
          conv = base / tasas[moneda];
        }
        el.textContent = `${conv.toFixed(2)} ${moneda}`;
      }
    });
    if (subtotalEl) {
      const baseSubtotal = parseFloat(subtotalEl.dataset.base ?? subtotalEl.dataset.amount);
      if (!isNaN(baseSubtotal)) {
        if (moneda === "CLP" && subtotalEl.dataset.original !== undefined) {
          subtotalEl.textContent = subtotalEl.dataset.original;
        } else {
          if (subtotalEl.dataset.original === undefined) {
            subtotalEl.dataset.original = subtotalEl.textContent;
          }
        let convSubtotal = baseSubtotal;
        if (moneda !== "CLP") {
          convSubtotal = baseSubtotal / tasas[moneda];
        }
        subtotalEl.textContent = `${convSubtotal.toFixed(2)} ${moneda}`;
        }
      }
    }
    if (envioEl) {
      const baseEnvio = parseFloat(envioEl.dataset.base ?? envioEl.dataset.amount);
      if (!isNaN(baseEnvio)) {
        if (moneda === "CLP" && envioEl.dataset.original !== undefined) {
          envioEl.textContent = envioEl.dataset.original;
        } else {
          if (envioEl.dataset.original === undefined) {
            envioEl.dataset.original = envioEl.textContent;
          }
        let convEnvio = baseEnvio;
        if (moneda !== "CLP") {
          convEnvio = baseEnvio / tasas[moneda];
        }
        envioEl.textContent = `${convEnvio.toFixed(2)} ${moneda}`;
        }
      }
    }
    if (totalEl) {
      const baseTotal = parseFloat(totalEl.dataset.base ?? totalEl.dataset.amount);
      if (!isNaN(baseTotal)) {
        if (moneda === "CLP" && totalEl.dataset.original !== undefined) {
          totalEl.textContent = totalEl.dataset.original;
        } else {
          if (totalEl.dataset.original === undefined) {
            totalEl.dataset.original = totalEl.textContent;
          }
        let convTotal = baseTotal;
        if (moneda !== "CLP") {
          convTotal = baseTotal / tasas[moneda];
        }
        totalEl.textContent = `${convTotal.toFixed(2)} ${moneda}`;
        }
      }
    }
  }
});
