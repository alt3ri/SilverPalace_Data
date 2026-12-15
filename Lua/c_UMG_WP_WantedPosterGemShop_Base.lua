local c_UMG_WP_WantedPosterGemShop_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WantedPosterGemShop_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemTooltip_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    R_Txt_CostNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Ct_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Level_Pre_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Details_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_SetUp_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Purchase_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_OpenBag_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_OpenBag_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_Purchase_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_Purchase_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:BindEvent_UMG_Common_Btn_SetUp_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:BindEvent_UMG_Common_Btn_SetUp_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_SetPurchaseDisable_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_SetPurchaseDisable_OnClicked Please override this function on Controller")
end

function c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_SetPurchaseEnable_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WantedPosterGemShop_Base:BindEvent_Btn_SetPurchaseEnable_OnClicked Please override this function on Controller")
end

return c_UMG_WP_WantedPosterGemShop_Base
