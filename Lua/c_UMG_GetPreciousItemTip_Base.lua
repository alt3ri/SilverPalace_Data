local c_UMG_GetPreciousItemTip_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GetPreciousItemTip_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WS_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Image_element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Element_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GetPreciousItemTip_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GetPreciousItemTip_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip_Base:OnShow Please override this function on Controller")
end

function c_UMG_GetPreciousItemTip_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GetPreciousItemTip_Base:BindEvent_Button_Item_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GetPreciousItemTip_Base:BindEvent_Button_Item_OnClicked Please override this function on Controller")
end

return c_UMG_GetPreciousItemTip_Base
