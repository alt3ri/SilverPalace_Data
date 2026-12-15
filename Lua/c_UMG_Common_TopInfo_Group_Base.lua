local c_UMG_Common_TopInfo_Group_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_TopInfo_Group_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPNamedSlot_Custom3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPNamedSlot_Custom2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPNamedSlot_Custom1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:BindEvent_UMG_Common_Rule_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:BindEvent_UMG_Common_Rule_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:BindEvent_UniFallView_Currency_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:BindEvent_UniFallView_Currency_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Common_TopInfo_Group_Base:BindEvent_UniFallView_Currency_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Common_TopInfo_Group_Base:BindEvent_UniFallView_Currency_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Common_TopInfo_Group_Base
