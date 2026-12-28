@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_MAIN_EMAIL_CDS
  provider contract transactional_query
  as projection on ZMAIN_EMAIL_CDS
{
    key Werks,
    key AppLevel,
    key EmailName,
    Username,
    
    EmailId,
    Ind,
    LocalCreatedBy,
    LocalCreatedAt,
    LocalLastChangedBy,
    LocalLastChangedAt,
    LastChangedAt
}
