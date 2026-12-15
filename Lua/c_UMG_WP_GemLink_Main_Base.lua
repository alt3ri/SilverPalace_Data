local c_UMG_WP_GemLink_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_GemLink_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Current_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    GemCombination_Remodel_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCombination_Remodel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GemCombination_Smelting_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCombination_Smelting_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Link_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemLink_Tips_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemLink_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Link_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GemCard_NodeDetails_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:BindEvent_Btn_Link_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:BindEvent_Btn_Link_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Remodel_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Remodel_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Remodel_UniFallView_List_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Remodel_UniFallView_List_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Smelting_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Smelting_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Smelting_UniFallView_List_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_WP_GemLink_Main_Base:BindEvent_GemCombination_Smelting_UniFallView_List_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_WP_GemLink_Main_Base
