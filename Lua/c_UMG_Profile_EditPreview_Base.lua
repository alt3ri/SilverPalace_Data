local c_UMG_Profile_EditPreview_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_EditPreview_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PreviewList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_Overlay_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_Platform_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_OnlineId_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_OnlineState_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_Text_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_Text_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_FriendTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PreviewList_FriendTitle_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PreviewList_Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_PersonalSignature_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_WidgetSwitcher_BtnState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerInfo_PlayerInformation_Btn_More_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PlayerInfo_PlayerInformation_PlayerUID_Img_Copy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Profile_EditPreview_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Profile_EditPreview_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Profile_EditPreview_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Profile_EditPreview_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Profile_EditPreview_Base:OnShow Please override this function on Controller")
end

function c_UMG_Profile_EditPreview_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Profile_EditPreview_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Profile_EditPreview_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_EditPreview_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Profile_EditPreview_Base
