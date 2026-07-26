sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"cartabanco/invoicelist/test/integration/pages/InvoiceHeaderList",
	"cartabanco/invoicelist/test/integration/pages/InvoiceHeaderObjectPage",
	"cartabanco/invoicelist/test/integration/pages/InvoiceItemObjectPage"
], function (JourneyRunner, InvoiceHeaderList, InvoiceHeaderObjectPage, InvoiceItemObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('cartabanco/invoicelist') + '/test/flp.html#app-preview',
        pages: {
			onTheInvoiceHeaderList: InvoiceHeaderList,
			onTheInvoiceHeaderObjectPage: InvoiceHeaderObjectPage,
			onTheInvoiceItemObjectPage: InvoiceItemObjectPage
        },
        async: true
    });

    return runner;
});

