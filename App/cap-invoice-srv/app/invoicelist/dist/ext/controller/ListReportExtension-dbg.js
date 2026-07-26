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

  return {
    onGenerarPDF: async function (oContext, aSelectedContexts) {
      if (!aSelectedContexts || aSelectedContexts.length === 0) {
        return;
      }

      const aInvoiceNumbers = aSelectedContexts.map(function (oCtx) {
        return oCtx.getObject().InvoiceNumber;
      });

      try {
        const oModel = aSelectedContexts[0].getModel();
        const oAction = oModel.bindContext("/generarPDF(...)");
        oAction.setParameter("invoiceNumbers", aInvoiceNumbers);
        await oAction.execute();

        const oResult = oAction.getBoundContext().getObject();
        const aResults = Array.isArray(oResult) ? oResult : (oResult && oResult.value) || [];

        aResults.forEach(downloadPdf);

        MessageToast.show(`Se generaron ${aResults.length} PDF(s) correctamente`);
      } catch (oError) {
        MessageBox.error(
          "Error al generar los PDFs: " + ((oError && oError.message) || oError)
        );
      }
    }
  };
});
