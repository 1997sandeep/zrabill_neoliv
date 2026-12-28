@EndUserText.label: 'tmg'
@ObjectModel: {
    query: {
        implementedBy: 'ABAP:ZCL_CUSTOM_FILED_TMG'
    }
}
define custom entity zf4_testtmg

{
   key companycode       : abap.numc(4) ;
  key businessplace     : abap.char(4) ;
  sectioncode           : abap.char(4);
  
}
