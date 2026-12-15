local c_UMG_BW_EOUI_ObserveInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_EOUI_ObserveInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    MonsterInfoVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MonsterInfoText_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MonsterInfoText_Organization = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_MonsterInfoCharacter = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_MonsterInfoMonster = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_MonsterInfoReward = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherIndex_Platform = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SwitcherIndex_ObserveState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_Identify = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExposeProgress = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_ExitObserveButton_Normal = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SwitcherIndex_Progress = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HumanInfoText_Area = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HumanInfoText_Desc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_ExitObserveButton_Danger = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_ExposeButton = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExposeButtonVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StaticText_MonsterDanger = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HumanInfoText_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_RedVFX = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SwitcherIndex_DropState = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_NoDrop = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Danger_Level_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_DangerLevel_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_BW_EOUI_ObserveInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_EOUI_ObserveInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_EOUI_ObserveInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_EOUI_ObserveInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_EOUI_ObserveInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_EOUI_ObserveInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_EOUI_ObserveInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_EOUI_ObserveInfo_Base:BindEvent_Button_Expose_Moblie_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BW_EOUI_ObserveInfo_Base:BindEvent_Button_Expose_Moblie_OnClicked Please override this function on Controller")
end

return c_UMG_BW_EOUI_ObserveInfo_Base
