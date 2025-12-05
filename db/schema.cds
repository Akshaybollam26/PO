using { cuid, Currency } from '@sap/cds/common';

namespace PO.db;

context Master{
    entity VendorMaster : cuid{
        VendorCode : String;
        VendorName : String;
        Address    : {
            Street: String;
            City      : String;
            State     : String;
            Country   : String;
            PostalCode: String;
        };
        GSTNo      : String;
        Contact    : {
            ContactPerson: String;
            Phone        : String;
            Email        : String;
        };
        PaymentTerms: Integer;
        Flag : String(1) enum {
            Active    = 'A';
            Inactive  = 'I';
        };
    };
    entity MaterialMaster: cuid{
        MaterialCode: String;
        MaterialDescriprion: String;
        MaterialType: String;
        UoM: String;
        StandardPrice: Decimal;
        GST: Decimal;
        Flag: String(1) enum {
            Active    = 'A';
            Inactive  = 'I';
        };
    }
}

context POMgmt{
    entity POHeader : cuid{
        PONumber : String;  
        Vendor : Association to Master.VendorMaster;  
        CompanyCode : String;  
        Currency : String;  
        DocumentDate : Date;  
        DeliveryDate : Date;  
        PaymentTerms : Integer;  
        TotalPOValue : Decimal;  
        Status : String enum{
            Draft;
            Submitted;
            Approved;
            Rejected;
            Closed;
            Cancelled;
        };  
        CreatedBy : String;  
        CreatedAt : DateTime;  
        ApprovedBy : String;  
        ApprovedAt : DateTime;  
        Remarks : String;
    }
    entity POItems: cuid{
        POHeader        : Association to POHeader; 
        LineItemNo      : Integer;
        Material        : Association to Master.MaterialMaster;
        Description     : String;
        Quantity        : Decimal;
        UoM             : String;
        NetPrice        : Decimal;
        Discount        : Decimal;
        GST             : Decimal;
        LineItemNetValue: Decimal;
        ReceivedQuantity: Decimal;
        OpenQuantity    : Decimal;
        Status          : String enum{
            Open;
            PartiallyReceived;
            FullyReceived;
            Cancelled
        };
    }
}

context GoodsRecipet{
    entity GRHeader: cuid{
        GRNumber         : String;
        POReference      : Association to POMgmt.POHeader not null;  
        GRDate           : Date;  
        WarehouseLocation: String;  
        Status           : String enum{
            Draft;
            Posted;
        };  
        CreatedBy        : String;  
        CreatedAt        : DateTime;
    }
    entity GRItems : cuid{
        GRID             : Association to GRHeader;
        POItemReference  : Association to POMgmt.POItems;
        ReceivedQuantity : Decimal;
        UoM              : String;
        BatchNumber      : String;
        Remarks          : String;
    } 
}

context VendorInvoiceMgmt{
    entity InvoiceHeader:cuid{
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
        CreatedBy           : String;
        CreatedAt           : DateTime;
        VerifiedBy          : String;
        VerifiedAt          : DateTime;
        PostedBy            : String;
        PostedAt            : DateTime;
    }
    entity InvoiceItems : cuid {
        InvoiceID           : Association to InvoiceHeader;
        POItemReference     : Association to POMgmt.POItems;
        GRItemReference     : Association to many GoodsRecipet.GRItems;
        QuantityInvoiced    : Decimal;
        UoM                 : String;
        NetPrice            : Decimal;
        DiscountPercentage  : Decimal;
        GSTPercentage       : Decimal;
        LineNetAmount       : Decimal;
        LineTaxAmount       : Decimal;
        LineTotalAmount     : Decimal;
    }
}