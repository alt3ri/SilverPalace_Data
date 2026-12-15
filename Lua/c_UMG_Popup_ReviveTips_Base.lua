local c_UMG_Popup_ReviveTips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_ReviveTips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_ReviveTips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_ReviveTips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_ReviveTips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_ReviveTips_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_ReviveTips_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_ReviveTips_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_ReviveTips_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Popup_ReviveTips_Base
