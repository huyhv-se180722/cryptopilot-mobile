// CryptoPilot metric chart page (SCR-11: open interest and long/short
// ratio; ADR-012, D-144). Lines over time in the theme of the candle chart.
// The app drives it through the Host channel; values arrive as decimal
// strings and become numbers only here, to draw. A point is drawn where it
// exists; a gap is never filled.
(function () {
  const L = LightweightCharts;
  let chart, theme, series = [], data = null;

  function post(m) { Host.postMessage(JSON.stringify(m)); }

  // left: a second unit shares the chart (open interest and its value).
  function layout(t, left) {
    return {
      // The app language (D-169), never the device's.
      localization: { locale: t.locale || 'en' },
      layout: { background: { type: 'solid', color: t.bg }, textColor: t.text, attributionLogo: true },
      grid: { vertLines: { color: t.grid }, horzLines: { color: t.grid } },
      // A few days of bars stay bars, not blocks across the chart (emulator
      // release check 2026-12-08).
      timeScale: { timeVisible: true, secondsVisible: false, borderColor: t.grid, maxBarSpacing: 40 },
      rightPriceScale: { borderColor: t.grid },
      leftPriceScale: { visible: left, borderColor: t.grid },
    };
  }

  function hasLeft() {
    return !!data && data.lines.some(function (l) { return l.scale === 'left'; });
  }

  window.init = function (t) {
    theme = t;
    chart = L.createChart(document.getElementById('c'), Object.assign({
      autoSize: true,
      handleScroll: { vertTouchDrag: false },
    }, layout(t, false)));
    // The WebView may lay the page out after the lines arrive: a fit made at
    // width 0 left every point at the right edge (release check 2026-12-08).
    chart.timeScale().subscribeSizeChange(function () {
      if (data) chart.timeScale().fitContent();
    });
    post({ type: 'ready' });
  };

  window.setTheme = function (t) {
    theme = t;
    chart.applyOptions(layout(t, hasLeft()));
  };

  // d: { offset: seconds added to every time (BR-08, the library draws UTC
  // only), lines: [{ color, scale: 'left' | 'right', format: 'amount' |
  // 'ratio' | 'usdt', kind?: 'histogram', negativeColor?, points:
  // [[seconds, 'decimal'], …] oldest first }] }.
  window.setLines = function (d) {
    data = d;
    series.forEach(function (s) { chart.removeSeries(s); });
    series = [];
    chart.applyOptions(layout(theme, hasLeft()));
    d.lines.forEach(function (l) {
      // Amounts in K / M / B, ratios at four decimals, as on the web; USDT
      // at two.
      const priceFormat = l.format === 'amount' ? { type: 'volume' }
        : l.format === 'usdt' ? { type: 'price', precision: 2, minMove: 0.01 }
        : { type: 'price', precision: 4, minMove: 0.0001 };
      const bars = l.kind === 'histogram';
      const s = bars
        ? chart.addSeries(L.HistogramSeries, {
          color: l.color, priceScaleId: l.scale, priceLineVisible: false, priceFormat: priceFormat,
        })
        : chart.addSeries(L.LineSeries, {
          color: l.color, lineWidth: 2, priceScaleId: l.scale, priceLineVisible: false, priceFormat: priceFormat,
        });
      s.setData(l.points.map(function (p) {
        const v = +p[1];
        // A bar below zero takes the negative colour when one is given.
        return bars && v < 0 && l.negativeColor
          ? { time: p[0] + d.offset, value: v, color: l.negativeColor }
          : { time: p[0] + d.offset, value: v };
      }));
      series.push(s);
    });
    chart.timeScale().fitContent();
  };

  window.onerror = function (m) { post({ type: 'log', msg: String(m) }); };
})();
