using { PO.db.Master, PO.db.POMgmt, PO.db.VendorInvoiceMgmt, PO.db.GoodsRecipet, PO.db } from '../db/schema';

service POSrv {
    entity VendorMaster as projection on Master.VendorMaster;
    entity MaterialMaster as projection on Master.MaterialMaster;
    entity POHeader as projection on POMgmt.POHeader;
    entity POItems as projection on POMgmt.POItems;
    entity InvoiceHeader as projection on VendorInvoiceMgmt.InvoiceHeader;
    entity InvoiceItems as projection on VendorInvoiceMgmt.InvoiceItems;
    entity GRHeader as projection on GoodsRecipet.GRHeader;
    entity GRItems as projection on GoodsRecipet.GRItems;
    entity Audit as projection on db.audit;
}