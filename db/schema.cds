using {
    Addresses,
    primary,
    material_type,
    uom,
    currency,
    Payment_Terms,
    approved_aspect,
    secondary,
    audit_aspect
} from './types';

namespace PO.db;

context Master {
    entity VendorMaster : primary {
        key vm_ID            : String;
            vm_Code          : String not null;
            vm_FirstName     : String(15);
            vm_LastName      : String(15);
            vm_Name          : String = vm_FirstName || ' ' || vm_LastName;
            vm_Address       : Addresses;
            vm_GSTNo         : String(35) not null;
            vm_ContactPerson : String;
            vm_Phone         : String;
            vm_Email         : String;
            vm_PaymentTerms  : String(7) default '30 days';
            vm_is_active     : String(8) not null default 'Inactive';
            vm_inv           : Composition of many VendorInvoiceMgmt.InvoiceHeader on vm_inv.Vendor = $self;
            vm_pur           : Composition of many POMgmt.POHeader on vm_pur.Vendor = $self;
    };

    entity MaterialMaster : primary {
        key mm_ID            : UUID;
            mm_Code          : String(20) not null default 'Does Not Exist';
            mm_Descriprion   : String(255) default 'No Description Provided';
            mm_MaterialType  : material_type;
            mm_UoM           : uom;
            mm_StandardPrice : Decimal;
            mm_GST           : Decimal;
            mm_is_active     : String(1) default 'Inactive';
            mm_poitems       : Composition of many POMgmt.POItems on mm_poitems.Material = $self; 
    }
}

context POMgmt {
    entity POHeader : primary {
        key POID            : UUID not null;
            PONumber        : String not null;
            Vendor          : Association to one Master.VendorMaster;
            PO_CompanyCode  : String(10) not null default 'N/A';
            PO_Org          : String(10) not null default 'N/A';
            PO_Currency     : currency;
            PO_DocumentDate : Date;
            PO_DeliveryDate : Date;
            PO_PaymentTerms : Payment_Terms;
            TotalPOValue    : Decimal;
            Status          : String default 'Draft';
            PO_Approved     : approved_aspect;
            Remarks         : String;
            po_poi          : Composition of many POItems on po_poi.POHeader=$self;
    }

    entity POItems : primary {
        key POItemID         : UUID;
            POHeader         : Association to POHeader;
            LineItemNo       : Integer;
            Material         : Association to one Master.MaterialMaster;
            Description      : String;
            Quantity         : Integer;
            UoM              : String;
            NetPrice         : Decimal;
            Discount         : Decimal;
            GST              : Decimal;
            LineItemNetValue : Decimal = (
                Quantity * NetPrice
            )-(
                Quantity * NetPrice
            ) * Discount / 100;
            ReceivedQuantity : Decimal;
            OpenQuantity     : Decimal;
            Status           : String enum {
                Open;
                PartiallyReceived;
                FullyReceived;
                Cancelled
            };
            poi_gri          : Composition of many GoodsRecipet.GRItems on poi_gri.POItemReference = $self;
            poi_invi         : Composition of many VendorInvoiceMgmt.InvoiceItems on poi_invi.POItemReference = $self;
    }
}

context GoodsRecipet {
    entity GRHeader : primary {
        key GRID: String;
        GRNumber          : String;
        POReference       : Association to POMgmt.POHeader not null;
        GRDate            : Date;
        WarehouseLocation : String;
        Status            : String enum {
            Draft;
            Posted;
        };
        grh_gri           : Composition of many GRItems on grh_gri.GRID=$self;

    }

    entity GRItems : primary {
        key GRItemID : String(20);
        GRID             : Association to GRHeader;
        POItemReference  : Association to one POMgmt.POItems;
        ReceivedQuantity : Decimal;
        UoM              : String;
        BatchNumber      : String;
        Remarks          : String;
        // assoc: Association to one POMgmt.POItems on assoc.POItemID = POItemReference;
    }
}

context VendorInvoiceMgmt {
    entity InvoiceHeader : primary {
        key InvoiceID            : UUID;
        InvoiceNumber        : String;
        Vendor               : Association to Master.VendorMaster;
        ReferencePO          : Association to POMgmt.POHeader not null;
        ReferenceGR          : Association to many GoodsRecipet.GRHeader;
        InvoiceDate          : Date;
        PostingDate          : Date;
        Currency             : String;
        TotalAmountBeforeTax : Decimal;
        TaxAmount            : Decimal;
        TotalAmount          : Decimal;
        Status               : String enum {
            Draft;
            Verified;
            Posted;
            Rejected;
            Cancelled;
        };
        VerifiedBy           : String;
        VerifiedAt           : DateTime;
        PostedBy             : String;
        PostedAt             : DateTime;
        invh_invi            : Composition of many InvoiceItems on invh_invi.InvoiceID=$self;
    }

    entity InvoiceItems : primary {
        key InvoiceItemID: String(10);
        InvoiceID          : Association to InvoiceHeader;
        POItemReference    : Association to POMgmt.POItems;
        GRItemReference    : Association to many GoodsRecipet.GRItems;
        QuantityInvoiced   : Decimal;
        UoM                : String;
        NetPrice           : Decimal;
        DiscountPercentage : Decimal;
        GSTPercentage      : Decimal;
        LineNetAmount      : Decimal;
        LineTaxAmount      : Decimal;
        LineTotalAmount    : Decimal;
    }
}
entity audit : secondary {
    // key error_id     : UUID;
    error_status : String(10) default '404';
    audit_status : String(10) default 'Changed';
    audit_log    : audit_aspect;
}
