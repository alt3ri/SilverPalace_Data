local c_UMG_Profile_PlayerIShare_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_PlayerIShare_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Share_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Save_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Save_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Share_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Share_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Screenshot_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Screenshot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:OnShow Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:BindEvent_Btn_Save_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:BindEvent_Btn_Save_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:BindEvent_UniFallView_Share_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:BindEvent_UniFallView_Share_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:BindEvent_UniFallView_Share_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:BindEvent_UniFallView_Share_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Profile_PlayerIShare_Base:BindEvent_UniFallView_Share_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Profile_PlayerIShare_Base:BindEvent_UniFallView_Share_BP_OnEntryInitialized Please override this function on Controller")
end

return c_UMG_Profile_PlayerIShare_Base
