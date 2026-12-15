local c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Level_Light_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Level_Light_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnShow Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base:OnHidden Please override this function on Controller")
end

return c_UMG_UrbanMemoryUI_Submit_OverView_Item_Base
