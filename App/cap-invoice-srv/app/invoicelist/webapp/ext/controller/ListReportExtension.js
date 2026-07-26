sap.ui.define([
  "sap/m/MessageToast",
  "sap/m/MessageBox"
], function (MessageToast, MessageBox) {
  "use strict";

  function base64ToPdfBlob(sBase64) {
    const sByteCharacters = atob(sBase64);
    const aByteNumbers = new Array(sByteCharacters.length);
    for (let i = 0; i < sByteCharacters.length; i++) {
      aByteNumbers[i] = sByteCharacters.charCodeAt(i);
    }
    const oByteArray = new Uint8Array(aByteNumbers);
    return new Blob([oByteArray], { type: "application/pdf" });
  }

  function downloadPdf(oPdf) {
    const oBlob = base64ToPdfBlob(oPdf.pdfBase64);
    const sUrl = window.URL.createObjectURL(oBlob);
    const oLink = document.createElement("a");
    oLink.href = sUrl;
    oLink.download = oPdf.fileName;
    document.body.appendChild(oLink);
    oLink.click();
    document.body.removeChild(oLink);
    window.URL.revokeObjectURL(sUrl);
  }

  async function callGenerarPDF(aSelectedContexts) {
    const aInvoiceNumbers = aSelectedContexts.map(function (oCtx) {
      return oCtx.getObject().InvoiceNumber;
    });

    const oModel = aSelectedContexts[0].getModel();
    const oAction = oModel.bindContext("/generarPDF(...)");
    oAction.setParameter("invoiceNumbers", aInvoiceNumbers);
    await oAction.execute();

    const oResult = oAction.getBoundContext().getObject();
    return Array.isArray(oResult) ? oResult : (oResult && oResult.value) || [];
  }

  function groupInvoiceNumbersByCustomer(aSelectedContexts) {
    const oGroups = {};
    aSelectedContexts.forEach(function (oCtx) {
      const oInvoice = oCtx.getObject();
      if (!oGroups[oInvoice.CustomerID]) {
        oGroups[oInvoice.CustomerID] = [];
      }
      oGroups[oInvoice.CustomerID].push(oInvoice.InvoiceNumber);
    });
    return oGroups;
  }

  return {
    onGenerarPDF: async function (oContext, aSelectedContexts) {
      if (!aSelectedContexts || aSelectedContexts.length === 0) {
        return;
      }

      try {
        const aResults = await callGenerarPDF(aSelectedContexts);

        aResults.forEach(downloadPdf);

        MessageToast.show(`Se generaron ${aResults.length} PDF(s) correctamente`);
      } catch (oError) {
        MessageBox.error(
          "Error al generar los PDFs: " + ((oError && oError.message) || oError)
        );
      }
    },

    onEnviarCorreo: async function (oContext, aSelectedContexts) {
      if (!aSelectedContexts || aSelectedContexts.length === 0) {
        return;
      }

      let aResults;
      try {
        aResults = await callGenerarPDF(aSelectedContexts);
      } catch (oError) {
        MessageBox.error(
          "Error al generar los PDFs: " + ((oError && oError.message) || oError)
        );
        return;
      }

      const oInvoiceNumbersByCustomer = groupInvoiceNumbersByCustomer(aSelectedContexts);
      const oModel = aSelectedContexts[0].getModel();
      let iSuccessCount = 0;

      for (const oResult of aResults) {
        try {
          const oAction = oModel.bindContext("/enviarCorreo(...)");
          oAction.setParameter("pdfBase64", oResult.pdfBase64);
          oAction.setParameter("customerId", oResult.customerId);
          oAction.setParameter(
            "invoiceNumbers",
            oInvoiceNumbersByCustomer[oResult.customerId] || []
          );
          await oAction.execute();

          const oEnvio = oAction.getBoundContext().getObject();
          if (oEnvio && oEnvio.success) {
            iSuccessCount++;
            MessageToast.show(oEnvio.resultMessage || `Correo enviado a ${oResult.customerName}`);
          } else {
            MessageToast.show(
              `Error (${oResult.customerName}): ` + ((oEnvio && oEnvio.resultMessage) || "No se pudo enviar el correo")
            );
          }
        } catch (oError) {
          MessageToast.show(
            `Error al enviar correo a ${oResult.customerName}: ` + ((oError && oError.message) || oError)
          );
        }
      }

      if (aResults.length > 1) {
        MessageToast.show(`${iSuccessCount} de ${aResults.length} correos enviados`);
      }
    }
  };
});
