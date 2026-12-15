local c_UMG_SelectGift_Popup_ListItem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SelectGift_Popup_ListItem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_CheckBox_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_OwnerNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_ListItem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_ListItem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem_Base:OnShow Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_ListItem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem_Base:OnHidden Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_ListItem_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_SelectGift_Popup_ListItem_Base:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_SelectGift_Popup_ListItem_Base:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_SelectGift_Popup_ListItem_Base
