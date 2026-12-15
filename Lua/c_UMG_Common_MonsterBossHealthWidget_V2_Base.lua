local c_UMG_Common_MonsterBossHealthWidget_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BossName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HealthPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HealthPercentDelay = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRich_Damage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_Delay_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Hit_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pro_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Delay_1_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Delay_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pro_Dizziness_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_HealthLock_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_HealthLock_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_LockDelay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Lock_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_MonsterBossHealthWidget_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_MonsterBossHealthWidget_V2_Base
