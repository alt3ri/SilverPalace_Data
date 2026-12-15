local c_UMG_Friend_List_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_List_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PlayerHead_Img_PlayerHead_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Img_Frame_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Accept_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FriendTitle_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    FriendTitle_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Cancel_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FriendTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    OnlineState_Img_Online_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    OnlineState_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    OnlineId_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Platform_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Remove_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AddFriend_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AddFriend_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Chat_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Remove_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Friend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Applied_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    OnlineId_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Overlay_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Spacer_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_List_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_List_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_List_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_List_Base:BindEvent_Btn_Chat_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:BindEvent_Btn_Chat_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_List_Base:BindEvent_Btn_AddFriend_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:BindEvent_Btn_AddFriend_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_List_Base:BindEvent_Btn_Remove_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:BindEvent_Btn_Remove_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_List_Base:BindEvent_Btn_Cancel_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:BindEvent_Btn_Cancel_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_List_Base:BindEvent_Btn_Accept_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_List_Base:BindEvent_Btn_Accept_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Friend_List_Base
