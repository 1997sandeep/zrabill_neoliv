@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR to Pay report Downpayment'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZMM_PRPAY_DOWNP 
as select from zmmt_scp_rab_ad1

{
    key ebeln,
    key ra_bill_no,
    sum(tot_adv) as DownpAmt,
    prinvoice_date
   
}
group by
    ebeln,
    ra_bill_no,
    prinvoice_date
