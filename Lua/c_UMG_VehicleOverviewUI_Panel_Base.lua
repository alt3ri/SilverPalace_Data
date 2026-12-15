local c_UMG_VehicleOverviewUI_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_VehicleOverviewUI_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TalentInfo_Text_TalentInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentInfo_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TalentInfo_Text_Value_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Detail_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Panel_Base:BindEvent_AttrList_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel_Base:BindEvent_AttrList_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_VehicleOverviewUI_Panel_Base:BindEvent_Btn_Detail_Btn_AttrDetails_OnClicked()
  _SP.Logger.LogWarn("c_UMG_VehicleOverviewUI_Panel_Base:BindEvent_Btn_Detail_Btn_AttrDetails_OnClicked Please override this function on Controller")
end

return c_UMG_VehicleOverviewUI_Panel_Base
