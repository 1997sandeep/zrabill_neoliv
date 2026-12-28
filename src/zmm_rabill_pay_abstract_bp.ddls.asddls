@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Fetch Business Section Code'
define root view entity ZMM_RABILL_PAY_ABSTRACT_BP
//  as select from zmmt_scp_buscode as a
  as select from ztbl_companycode as b //on a.companycode = b.companycode and a.businessplace = b.businessplace               
   left outer join  zmmt_scp_buscode as a on a.companycode = b.companycode and a.businessplace = b.businessplace               
{
  key b.companycode       as CompanyCode,
  key b.businessplace     as BusinessPlace,
//  key a.businessplace     as SectionCode,
  key b.sectioncode     as SectionCode,
      a.businessplacedesc as Descr
//} group by companycode , businessplace , businessplacedesc
//} group by a.companycode , a.businessplace , a.businessplacedesc,b.sectioncode
} group by b.companycode , b.businessplace , a.businessplacedesc,b.sectioncode
