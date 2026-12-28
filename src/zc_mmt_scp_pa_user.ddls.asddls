@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_MMT_SCP_PA_USER
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_MMT_SCP_PA_USER
{
  key UserId,
  UserName,
  LocalCreatedBy,
  LocalCreatedAt,
  LocalLastChangedBy,
  LocalLastChangedAt,
  LastChangedAt
  
}
