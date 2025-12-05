using {
    managed,
    cuid,
    Currency
} from '@sap/cds/common';

aspect primary : managed {};
aspect secondary : cuid, managed {};

type Addresses : {
    Street     : String(30) default 'Prashanth Hills RNo: 1';
    City       : String(30) default 'Hyderabad';
    State      : String(30) default 'Telangana';
    Country    : String(30) default 'India';
    PostalCode : Integer default '112233';
};

type material_type {
    raw_material : String(15) not null default 'Input Type of Raw Material';
    service      : String(30);
    others       : String(30);
}

type uom {
    UoM : String(3) default 'KG';
}

type currency{
    cuky : String(3) default 'USD';
}

type Payment_Terms{
    term : String(10) default 'UST';
}

type approved_aspect{
    po_approved_by : String(10) default 'BTP';
    po_approved_at : DateTime;
}
type audit_aspect {
    auditby     : String(10);
    auditat     : DateTime;
    verifiedby  : String(10);
    verifiedat  : DateTime;
    approved_by : String(10);
    approved_at : DateTime
}