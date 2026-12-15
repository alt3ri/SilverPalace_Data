local c_UMG_Friend_ReportMain_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_ReportMain_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Description_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Description_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:BindEvent_Tab_LeftText_List_UniFallView_Tab_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:BindEvent_Tab_LeftText_List_UniFallView_Tab_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:BindEvent_Tab_LeftText_List_UniFallView_Tab_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:BindEvent_Tab_LeftText_List_UniFallView_Tab_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:BindEvent_UniFallView_PlayerInfo_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:BindEvent_UniFallView_PlayerInfo_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:BindEvent_Description_Text_Content_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:BindEvent_Description_Text_Content_OnTextChanged Please override this function on Controller")
end

function c_UMG_Friend_ReportMain_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_ReportMain_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Friend_ReportMain_Base
