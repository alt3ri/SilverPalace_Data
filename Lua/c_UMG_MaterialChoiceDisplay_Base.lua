local c_UMG_MaterialChoiceDisplay_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MaterialChoiceDisplay_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPRich_Obtain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_Materials_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    List_Consumables_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_EquipsParts_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MaterialChoiceDisplay_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MaterialChoiceDisplay_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay_Base:OnShow Please override this function on Controller")
end

function c_UMG_MaterialChoiceDisplay_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MaterialChoiceDisplay_Base:BindEvent_List_Consumables_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay_Base:BindEvent_List_Consumables_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_MaterialChoiceDisplay_Base:BindEvent_List_Consumables_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_MaterialChoiceDisplay_Base:BindEvent_List_Consumables_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_MaterialChoiceDisplay_Base
