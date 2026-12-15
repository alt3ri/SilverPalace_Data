local c_UMG_RealtySystem_ListScreen_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_ListScreen_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_TravelingSalon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_108_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Patrol_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Dispatch_Tab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Tab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:BindEvent_UniFallView_TravelingSalon_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:BindEvent_UniFallView_TravelingSalon_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:BindEvent_UniFallView_TravelingSalon_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:BindEvent_UniFallView_TravelingSalon_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_RealtySystem_ListScreen_Base:BindEvent_UniFallView_TravelingSalon_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen_Base:BindEvent_UniFallView_TravelingSalon_BP_OnEntryInitialized Please override this function on Controller")
end

return c_UMG_RealtySystem_ListScreen_Base
