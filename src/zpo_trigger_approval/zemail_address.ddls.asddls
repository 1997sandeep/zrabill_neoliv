@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'cds for email address'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZEMAIL_ADDRESS as select from I_User
{
    key UserID,
    UserDescription,
    IsTechnicalUser,
    AddressPersonID,
    AddressID,
    BusinessPartnerUUID,
    /* Associations */
    _AddrCurDefaultEmailAddress.EmailAddress,
    _BusinessPartner,
    _UserAddress
}
