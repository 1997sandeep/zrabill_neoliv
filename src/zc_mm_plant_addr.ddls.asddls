@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZC_MM_PLANT_ADDR
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_MM_PLANT_ADDR
{
  key Plant,
  Houseno,
  Streetno1,
  Streetno2,
  Pincode,
  City,
  Region,
  Country,
  Localcreatedby,
  Localcreatedat,
  Locallastchangedby,
  Locallastchangedat,
  Lastchangedat
  
}
