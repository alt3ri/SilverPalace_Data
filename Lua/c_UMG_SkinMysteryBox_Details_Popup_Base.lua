local c_UMG_SkinMysteryBox_Details_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Details_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Details_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Details_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Details_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Details_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Details_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Details_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_SkinMysteryBox_Details_Popup_Base
