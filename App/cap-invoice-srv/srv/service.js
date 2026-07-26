const cds = require('@sap/cds');
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer');
const Handlebars = require('handlebars');

const mesesEs = ['enero','febrero','marzo','abril','mayo','junio','julio','agosto','septiembre','octubre','noviembre','diciembre'];

const templatePath = path.join(__dirname, '..', 'templates', 'invoice-form.html');
const templateSource = fs.readFileSync(templatePath, 'utf8');
const template = Handlebars.compile(templateSource);

module.exports = cds.service.impl(async function () {
  const remote = await cds.connect.to('zui_invoiceheader');
  const { InvoiceHeader, InvoiceItem } = this.entities;

  this.on('READ', InvoiceHeader, async req => {
    const results = await remote.run(req.query);
    const camposImporte = ['ImporteNeto', 'ImporteIVA', 'ImporteBruto', 'RetencionISLR', 'RetencionTimbres', 'RetencionIVA', 'NetoACobrar'];
    const rows = Array.isArray(results) ? results : [results];
    rows.forEach(row => {
      camposImporte.forEach(field => {
        if (row[field] !== undefined && row[field] !== null) {
          row[field] = Number(row[field]).toFixed(2);
        }
      });
    });
    return results;
  });
  this.on('READ', InvoiceItem, req => remote.run(req.query));

  this.on('generarPDF', async req => {
    const { invoiceNumbers } = req.data;
    const { InvoiceHeader: RemoteHeader, InvoiceItem: RemoteItem } = remote.entities;

    const headers = await remote.run(
      SELECT.from(RemoteHeader).where({ InvoiceNumber: { in: invoiceNumbers } })
    );
    const items = await remote.run(
      SELECT.from(RemoteItem).where({ InvoiceNumber: { in: invoiceNumbers } })
    );

    const camposImporteHeader = ['ImporteNeto', 'ImporteIVA', 'ImporteBruto', 'RetencionISLR', 'RetencionTimbres', 'RetencionIVA', 'NetoACobrar'];
    const camposImporteItem = ['Precio', 'Total'];

    headers.forEach(h => {
      camposImporteHeader.forEach(field => {
        if (h[field] !== undefined && h[field] !== null) {
          h[field] = Number(h[field]).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        }
      });
    });

    items.forEach(it => {
      camposImporteItem.forEach(field => {
        if (it[field] !== undefined && it[field] !== null) {
          it[field] = Number(it[field]).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        }
      });
    });

    const customerGroups = new Map();
    for (const header of headers) {
      if (!customerGroups.has(header.CustomerID)) {
        customerGroups.set(header.CustomerID, {
          customerId: header.CustomerID,
          customerName: header.CustomerName,
          invoices: []
        });
      }
      customerGroups.get(header.CustomerID).invoices.push(header);
    }

    const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox'] });
    const results = [];

    try {
      for (const group of customerGroups.values()) {
        const invoiceNumbersInGroup = group.invoices.map(inv => inv.InvoiceNumber);
        const groupItems = items.filter(item => invoiceNumbersInGroup.includes(item.InvoiceNumber));
        const montoTotal = group.invoices.reduce((sum, inv) => sum + Number(String(inv.NetoACobrar || 0).replace(/,/g, '')), 0);
        const montoTotalFormateado = montoTotal.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

        const hoy = new Date();
        const primeraFactura = group.invoices[0];
        const fechaFactura = primeraFactura ? new Date(primeraFactura.InvoiceDate) : hoy;

        const html = template({
          customerId: group.customerId,
          customerName: group.customerName,
          fechaCarta: `${hoy.getDate()} de ${mesesEs[hoy.getMonth()]} de ${hoy.getFullYear()}`,
          fechaGeneracion: hoy.toLocaleDateString('es-VE'),
          mesFacturado: mesesEs[fechaFactura.getMonth()],
          anioFacturado: fechaFactura.getFullYear(),
          bancoCompensador: (primeraFactura && primeraFactura.BancoCompensador) || '____________________',
          nombreEmpresa: 'CORPORACIÓN SUICHE 7B, C.A.',
          invoices: group.invoices,
          items: groupItems,
          montoTotal: montoTotalFormateado
        });

        const page = await browser.newPage();
        try {
          await page.setContent(html, { waitUntil: 'networkidle0' });
          const pdfBuffer = await page.pdf({ format: 'A4' });

          results.push({
            customerId: group.customerId,
            customerName: group.customerName,
            fileName: `CartaBanco_${group.customerId}_${new Date().toISOString().slice(0, 10)}.pdf`,
            pdfBase64: Buffer.from(pdfBuffer).toString('base64')
          });
        } finally {
          await page.close();
        }
      }
    } finally {
      await browser.close();
    }
    return results;
  });

  this.on('enviarCorreo', async req => {
    const { pdfBase64, customerId, invoiceNumbers } = req.data;
    try {
      const result = await remote.send({
        method: 'POST',
        path: '/InvoiceHeader/com.sap.gateway.srvd.zui_invoiceheader.v0001.enviarCorreo',
        data: {
          pdfBase64,
          customerId,
          invoiceNumbers: (invoiceNumbers || []).join(',')
        }
      });
      return { resultMessage: result.resultMessage, success: result.success };
    } catch (err) {
      return { resultMessage: `Error enviando correo: ${err.message}`, success: false };
    }
  });
});
