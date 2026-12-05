document.addEventListener("DOMContentLoaded", () => {
  const selector = document.getElementById("selector-moneda");
  const precios = document.querySelectorAll(".price");
  const TASAS_FALLBACK = { CLP: 1, USD: 950, EUR: 980 };
  let tasas = { ...TASAS_FALLBACK };

  // Cargar tasas desde la API
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), 2500);

  fetch("https://mindicador.cl/api", { signal: controller.signal })
    .then(resp => resp.json())
    .then(data => {
      clearTimeout(timeoutId);
      tasas.USD = data.dolar.valor;
      tasas.EUR = data.euro.valor;
      aplicarCambio(selector.value);
    })
    .catch(err => {
      clearTimeout(timeoutId);
      if (err.name === "AbortError") {
        console.warn("Tiempo de espera agotado al obtener tasas");
      } else {
        console.warn("Error al obtener tasas, usando valores de respaldo", err);
      }
      tasas = { ...TASAS_FALLBACK };
      aplicarCambio(selector.value);
    });

  selector.addEventListener("change", () => aplicarCambio(selector.value));

  function aplicarCambio(moneda) {
    precios.forEach(el => {
      const base = parseFloat(el.dataset.base ?? el.textContent.trim());
      if (!isNaN(base)) {
        if (!el.dataset.original) {
          el.dataset.original = el.textContent.trim();
        }
        let conv = base;
        if (moneda !== "CLP") {
          conv = base / tasas[moneda];
        }
        el.textContent = `${conv.toFixed(2)} ${moneda}`;
      }
    });
  }

  function aplicarMonedaGuardada() {
    const guardada = localStorage.getItem("moneda-seleccionada");
    if (guardada && selector && tasas[guardada] !== undefined) {
      selector.value = guardada;
      aplicarCambio(guardada);
    }
  }

  window.addEventListener("storage", event => {
    if (event.key === "moneda-seleccionada" && event.newValue) {
      selector.value = event.newValue;
      aplicarCambio(event.newValue);
    }
  });

  selector.addEventListener("change", () => {
    const moneda = selector.value;
    localStorage.setItem("moneda-seleccionada", moneda);
    aplicarCambio(moneda);
  });

  const path = window.location.pathname;
  if (path.includes("catalogo") || path.includes("carrito")) {
    aplicarMonedaGuardada();
  }
});
