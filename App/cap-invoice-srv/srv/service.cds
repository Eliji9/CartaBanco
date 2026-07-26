using { zui_invoiceheader as external } from './external';

service InvoiceService {

  @readonly
  entity InvoiceHeader as projection on external.InvoiceHeader {
    *,
    @Common.Label : 'Importe Neto'
    @Common.Heading : 'Net Value'
    @Common.QuickInfo : 'Net Value in Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=NETWR'
    @Measures.ISOCurrency: Currency
    cast(ImporteNeto as Decimal(15,2))         as ImporteNeto,
    @Common.Label : 'Importe I.V.A.'
    @Common.Heading : 'Tax Amount'
    @Common.QuickInfo : 'Tax Amount in Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=MWSBP'
    @Measures.ISOCurrency: Currency
    cast(ImporteIVA as Decimal(13,2))          as ImporteIVA,
    @Common.Label : 'Importe Bruto'
    @Measures.ISOCurrency: Currency
    cast(ImporteBruto as Decimal(16,2))        as ImporteBruto,
    @Common.Label : 'Retenciones ISRL'
    @Common.Heading : 'WTax Amount'
    @Common.QuickInfo : 'Withholding Tax Amount in Local Currency'
    @Measures.ISOCurrency: Currency
    cast(RetencionISLR as Decimal(15,2))       as RetencionISLR,
    @Common.Label : 'Retenciones Timbres Fiscales'
    @Common.Heading : 'WTax Amount'
    @Common.QuickInfo : 'Withholding Tax Amount in Local Currency'
    @Measures.ISOCurrency: Currency
    cast(RetencionTimbres as Decimal(15,2))    as RetencionTimbres,
    @Common.Label : 'Retención I.V.A.'
    @Common.Heading : 'WTax Amount'
    @Common.QuickInfo : 'Withholding Tax Amount in Local Currency'
    @Measures.ISOCurrency: Currency
    cast(RetencionIVA as Decimal(15,2))        as RetencionIVA,
    @Common.Label : 'Neto a Cobrar'
    @Measures.ISOCurrency: Currency
    cast(NetoACobrar as Decimal(26,2))         as NetoACobrar
  } excluding { ImporteNeto, ImporteIVA, ImporteBruto, RetencionISLR, RetencionTimbres, RetencionIVA, NetoACobrar };

  @readonly
  entity InvoiceItem as projection on external.InvoiceItem;

  type PDFResult {
    customerId   : String(10);
    customerName : String(80);
    fileName     : String(100);
    pdfBase64    : LargeString;
  }

  action generarPDF(invoiceNumbers: array of String(10)) returns array of PDFResult;

  action enviarCorreo(pdfBase64: LargeString, customerId: String(10), invoiceNumbers: array of String(10)) returns { resultMessage: String; success: Boolean };

}