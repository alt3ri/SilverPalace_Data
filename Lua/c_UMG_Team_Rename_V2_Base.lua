local c_UMG_Team_Rename_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Rename_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TeamRename_Des = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Hint = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Num = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Tips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_TipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamRename_OK = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Cancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamRename_Title = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:BindEvent_Text_Name_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:BindEvent_Text_Name_OnTextChanged Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:BindEvent_Text_Name_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:BindEvent_Text_Name_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Btn_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Btn_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Btn_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Rename_V2_Base:BindEvent_UMG_Btn_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Team_Rename_V2_Base
