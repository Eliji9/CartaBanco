using { zui_invoiceheader as external } from './external';

service zui_invoiceheader {
  type ZDT_ENVIAR_CORREO_RES {
    message : String not null;
    success : Boolean not null;
  };

  @cds.external : true
  @cds.persistence.skip : true
  @Common.Label : 'Invoice Header - List Report'
  @UI.Facets : [
    {
      $Type: 'UI.ReferenceFacet',
      Label: 'Datos Generales',
      ID: 'Header',
      Target: @UI.Identification
    },
    {
      $Type: 'UI.ReferenceFacet',
      Label: 'Conceptos Facturados',
      ID: 'Items',
      Target: _Item.![@UI].LineItem
    }
  ]
  @UI.HeaderInfo.TypeName : 'Factura'
  @UI.HeaderInfo.TypeNamePlural : 'Facturas'
  @UI.HeaderInfo.Title.$Type : 'UI.DataField'
  @UI.HeaderInfo.Title.Value : InvoiceNumber
  @UI.Identification : [
    { $Type: 'UI.DataField', Value: InvoiceNumber },
    { $Type: 'UI.DataField', Value: InvoiceDate },
    { $Type: 'UI.DataField', Value: CustomerID },
    { $Type: 'UI.DataField', Value: CustomerName },
    { $Type: 'UI.DataField', Value: ImporteNeto },
    { $Type: 'UI.DataField', Value: ImporteIVA },
    { $Type: 'UI.DataField', Value: ImporteBruto },
    { $Type: 'UI.DataField', Value: RetencionISLR },
    { $Type: 'UI.DataField', Value: RetencionTimbres },
    { $Type: 'UI.DataField', Value: RetencionIVA },
    { $Type: 'UI.DataField', Value: NetoACobrar }
  ]
  @UI.LineItem : [
    {
      $Type: 'UI.DataField',
      Value: InvoiceNumber,
      @UI.Importance: #High
    },
    { $Type: 'UI.DataField', Value: InvoiceDate },
    { $Type: 'UI.DataField', Value: CustomerID },
    { $Type: 'UI.DataField', Value: CustomerName },
    { $Type: 'UI.DataField', Value: ImporteNeto },
    { $Type: 'UI.DataField', Value: ImporteIVA },
    { $Type: 'UI.DataField', Value: ImporteBruto },
    { $Type: 'UI.DataField', Value: RetencionISLR },
    { $Type: 'UI.DataField', Value: RetencionTimbres },
    { $Type: 'UI.DataField', Value: RetencionIVA },
    { $Type: 'UI.DataField', Value: NetoACobrar }
  ]
  @UI.SelectionFields : [ 'InvoiceDate', 'CustomerID' ]
  @Capabilities.NavigationRestrictions.RestrictedProperties : [
    { NavigationProperty: _Item, InsertRestrictions: { Insertable: false } }
  ]
  @Capabilities.SearchRestrictions.Searchable : true
  @Capabilities.SearchRestrictions.UnsupportedExpressions : #group
  @Capabilities.SearchRestrictions.SearchSyntax : 'https://url.sap/odata-search'
  @Capabilities.InsertRestrictions.Insertable : false
  @Capabilities.DeleteRestrictions.Deletable : false
  @Capabilities.UpdateRestrictions.Updatable : false
  @Capabilities.UpdateRestrictions.NonUpdatableNavigationProperties : [ '_Item' ]
  @Capabilities.UpdateRestrictions.QueryOptions.SelectSupported : true
  @Capabilities.FilterRestrictions.FilterExpressionRestrictions : [
    { Property: ImporteBruto, AllowedExpressions: 'MultiValue' },
    { Property: RetencionISLR, AllowedExpressions: 'MultiValue' },
    { Property: RetencionTimbres, AllowedExpressions: 'MultiValue' },
    { Property: RetencionIVA, AllowedExpressions: 'MultiValue' },
    { Property: NetoACobrar, AllowedExpressions: 'MultiValue' }
  ]
  entity InvoiceHeader {
    @Common.Label : 'Número Documento'
    @Common.IsUpperCase : true
    @Common.Heading : 'Bill. Doc.'
    @Common.QuickInfo : 'Billing Document'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=VBELN_VF'
    key InvoiceNumber : String(10) not null;
    @Common.Label : 'Fecha de Factura'
    @Common.Heading : 'Billing Date'
    @Common.QuickInfo : 'Billing Date'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=FKDAT'
    InvoiceDate : Date;
    @Common.Label : 'Cliente'
    @Common.IsUpperCase : true
    @Common.ValueListReferences : [
      '../../../../srvd_f4/sap/i_customer_vh/0001;ps=''srvd-zui_invoiceheader-0001'';va=''com.sap.gateway.srvd.zui_invoiceheader.v0001.et-zc_invoiceheader.customerid''/$metadata'
    ]
    @Common.Heading : 'Sold-to'
    @Common.QuickInfo : 'Sold-to Party'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=KUNAG'
    CustomerID : String(10) not null;
    @Common.Label : 'Nombre Cliente'
    @Common.Heading : 'Customer'
    @Common.QuickInfo : 'Name of Customer'
    CustomerName : String(80) not null;
    @Common.IsUpperCase : true
    @Common.ValueListReferences : [
      '../../../../srvd_f4/sap/i_companycodestdvh/0001;ps=''srvd-zui_invoiceheader-0001'';va=''com.sap.gateway.srvd.zui_invoiceheader.v0001.et-zc_invoiceheader.companycode''/$metadata'
    ]
    @Common.Label : 'Company Code'
    @Common.Heading : 'CoCd'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=BUKRS'
    CompanyCode : String(4) not null;
    @Common.IsDigitSequence : true
    @Common.Label : 'Fiscal Year'
    @Common.Heading : 'Year'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=GJAHR'
    FiscalYear : String(4) not null;
    @Common.IsUpperCase : true
    @Common.ValueListReferences : [
      '../../../../srvd_f4/sap/i_accountingdocumentstdvh/0001;ps=''srvd-zui_invoiceheader-0001'';va=''com.sap.gateway.srvd.zui_invoiceheader.v0001.et-zc_invoiceheader.accountingdocument''/$metadata'
    ]
    @Common.Label : 'Document Number'
    @Common.Heading : 'Doc. No.'
    @Common.QuickInfo : 'Document Number of an Accounting Document'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=BELNR_D'
    AccountingDocument : String(10) not null;
    @Common.IsCurrency : true
    @Common.IsUpperCase : true
    @Common.Label : 'Document Currency'
    @Common.Heading : 'Crcy'
    @Common.QuickInfo : 'SD Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=WAERK'
    Currency : String(5) not null;
    @Common.Label : 'Importe Neto'
    @Common.Heading : 'Net Value'
    @Common.QuickInfo : 'Net Value in Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=NETWR'
    @Measures.ISOCurrency : Currency
    ImporteNeto : Decimal(precision: 15) not null;
    @Common.Label : 'Importe I.V.A.'
    @Common.Heading : 'Tax Amount'
    @Common.QuickInfo : 'Tax Amount in Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=MWSBP'
    @Measures.ISOCurrency : Currency
    ImporteIVA : Decimal(precision: 13) not null;
    @Common.Label : 'Importe Bruto'
    @Measures.ISOCurrency : Currency
    ImporteBruto : Decimal(precision: 16) not null;
    @Common.Label : 'Retenciones ISRL'
    @Measures.ISOCurrency : Currency
    @Common.Heading : 'WTax Amount'
    @Common.QuickInfo : 'Withholding Tax Amount in Local Currency'
    RetencionISLR : Decimal(precision: 15) not null;
    @Common.Label : 'Retenciones Timbres Fiscales'
    @Measures.ISOCurrency : Currency
    @Common.Heading : 'WTax Amount'
    @Common.QuickInfo : 'Withholding Tax Amount in Local Currency'
    RetencionTimbres : Decimal(precision: 15) not null;
    @Common.Label : 'Retención I.V.A.'
    @Measures.ISOCurrency : Currency
    @Common.Heading : 'WTax Amount'
    @Common.QuickInfo : 'Withholding Tax Amount in Local Currency'
    RetencionIVA : Decimal(precision: 15) not null;
    @Common.Label : 'Neto a Cobrar'
    @Measures.ISOCurrency : Currency
    NetoACobrar : Decimal(precision: 26) not null;
    @Common.Label : 'Banco Compensador'
    BancoCompensador : String(20) not null;
    @Common.Composition : true
    _Item : Composition of many InvoiceItem on _Item._Header = $self;
  } actions {
    action enviarCorreo(
      pdfBase64 : String not null,
      customerId : String(10) not null,
      invoiceNumbers : String not null
    ) returns ZDT_ENVIAR_CORREO_RES not null;
  };

  @cds.external : true
  @cds.persistence.skip : true
  @Common.Label : 'Invoice Item - Object Page'
  @UI.Identification : [
    { $Type: 'UI.DataField', Value: Descripcion },
    { $Type: 'UI.DataField', Value: Cantidad },
    { $Type: 'UI.DataField', Value: Precio },
    { $Type: 'UI.DataField', Value: Total }
  ]
  @UI.LineItem : [
    { $Type: 'UI.DataField', Value: Descripcion, @UI.Importance: #High },
    { $Type: 'UI.DataField', Value: Cantidad },
    { $Type: 'UI.DataField', Value: Precio },
    { $Type: 'UI.DataField', Value: Total }
  ]
  @Capabilities.NavigationRestrictions.RestrictedProperties : [
    {
      NavigationProperty: _Header,
      InsertRestrictions: { Insertable: false }
    }
  ]
  @Capabilities.SearchRestrictions.Searchable : false
  @Capabilities.InsertRestrictions.Insertable : false
  @Capabilities.DeleteRestrictions.Deletable : false
  @Capabilities.UpdateRestrictions.Updatable : false
  @Capabilities.UpdateRestrictions.NonUpdatableNavigationProperties : [ '_Header' ]
  @Capabilities.UpdateRestrictions.QueryOptions.SelectSupported : true
  @Capabilities.FilterRestrictions.FilterExpressionRestrictions : [
    { Property: Cantidad, AllowedExpressions: 'MultiValue' },
    { Property: Precio, AllowedExpressions: 'MultiValue' },
    { Property: Total, AllowedExpressions: 'MultiValue' }
  ]
  entity InvoiceItem {
    @Common.IsUpperCase : true
    @Common.ValueListReferences : [
      '../../../../srvd_f4/sap/i_billingdocumentbasicstdvh/0001;ps=''srvd-zui_invoiceheader-0001'';va=''com.sap.gateway.srvd.zui_invoiceheader.v0001.et-zc_invoiceitem.invoicenumber''/$metadata'
    ]
    @UI.Hidden : true
    @Common.Label : 'Billing Document'
    @Common.Heading : 'Bill. Doc.'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=VBELN_VF'
    key InvoiceNumber : String(10) not null;
    @Common.IsDigitSequence : true
    @UI.Hidden : true
    @Common.Label : 'Item'
    @Common.QuickInfo : 'Billing Item'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=POSNR_VF'
    key InvoiceItem : String(6) not null;
    @Common.Label : 'Descripción'
    @Common.Heading : 'Item Description'
    @Common.QuickInfo : 'Short Text for Sales Order Item'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=ARKTX'
    Descripcion : String(40) not null;
    @Common.Label : 'Cantidad'
    @Measures.Unit : UnidadMedida
    @Common.Heading : 'Invoiced Quantity'
    @Common.QuickInfo : 'Actual Invoiced Quantity'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=FKIMG'
    Cantidad : Decimal(13, 3) not null;
    @Common.IsUnit : true
    @Common.Label : 'Sales Unit'
    @Common.Heading : 'SU'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=VRKME'
    UnidadMedida : String(3) not null;
    @Common.Label : 'Precio'
    @Measures.ISOCurrency : Currency
    @Common.Heading : 'Net Value'
    @Common.QuickInfo : 'Net Value of Billing item in Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=NETWR_FP'
    Precio : Decimal(precision: 15) not null;
    @Common.IsCurrency : true
    @Common.IsUpperCase : true
    @Common.Label : 'Document Currency'
    @Common.Heading : 'Crcy'
    @Common.QuickInfo : 'SD Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=WAERK'
    Currency : String(5) not null;
    @Common.Label : 'Total'
    @Measures.ISOCurrency : Currency
    @Common.Heading : 'Net Value'
    @Common.QuickInfo : 'Net Value of Billing item in Document Currency'
    @Common.DocumentationRef : 'urn:sap-com:documentation:key?=type=DE&id=NETWR_FP'
    Total : Decimal(precision: 15) not null;
    _Header : Association to one InvoiceHeader on _Header.InvoiceNumber = InvoiceNumber;
  };
};
