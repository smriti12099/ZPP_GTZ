@EndUserText.label: 'RPT_NAME'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_PP_FORMULATION'
@UI.headerInfo: {
typeName: 'Count',
typeNamePlural: 'Count'
}
define custom entity ZDD_FORMULATION
{
      @UI.facet: [{
          id: '1',
          purpose: #STANDARD,
          position: 10,
          label: 'Product',
          type: #IDENTIFICATION_REFERENCE
      }]
      
      @UI.identification: [{ label: 'product',position: 10 }]
      @UI.lineItem   : [{ position: 10, label: 'Material' }]
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'Material'
  key product        : abap.char(40);
  
      @UI.identification: [{ label: 'Material Description',position: 20 }]
      @UI.selectionField: [{ position: 20 }]
      @EndUserText.label: 'Description'
      @UI.lineItem   : [{ position: 20, label: 'Material Description' }]
      product_des    : abap.char(80);
      
      @UI.identification: [{ label: 'Formula Number',position: 30 }]
      @UI.lineItem   : [{ position: 30, label:  'Formula Number' }]
      formula_no     : abap.char(40);
      
      @UI.identification: [{ label: 'Formula Status',position: 40 }]
      @UI.lineItem   : [{ position: 40, label: 'Formula Status' }]
      formula_status : abap.char(40);

}
