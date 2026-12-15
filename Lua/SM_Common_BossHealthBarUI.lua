local SM_Common_BossHealthBarUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BossHealthBarUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BossHealthBarUI/SMC_Common_BossHealthBarUI"):New()
SM_Common_BossHealthBarUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_BossHealthBarUI/SL_Common_BossHealthBarUI"):New()

function SM_Common_BossHealthBarUI:OnConstruct(MainModuleConfig)
  self.bBossHealthWidgetOpen = false
end

function SM_Common_BossHealthBarUI:OnInitialize(MainModuleConfig)
end

function SM_Common_BossHealthBarUI:OnUnInitialize()
end

function SM_Common_BossHealthBarUI:IsMonsterHealthBarBossType(MonsterUniqueId)
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterSubModule then
    return false
  end
  local BattleMonsterSystem = BattleMonsterSubModule:GetSubModuleSystem("BattleMonster")
  if not BattleMonsterSystem then
    return false
  end
  local HealthBarType = BattleMonsterSystem:GetMonsterHealthWidgetType(MonsterUniqueId)
  if 4 ~= HealthBarType and 5 ~= HealthBarType then
    return false
  end
  return true, HealthBarType
end

function SM_Common_BossHealthBarUI:TryOpenBossHealthWidget(MonsterUniqueId, InstanceID)
  if not self:IsMonsterHealthBarBossType(MonsterUniqueId) then
    return false
  end
  if not self.bBossHealthWidgetOpen then
    local DecoratorSystem = self:GetSubModuleSystem("BossHealthBar_Decorator")
    if DecoratorSystem then
      DecoratorSystem:TrySetCurBossDecorator(InstanceID)
    else
      _SP.Logger.Log("[UMG_Boss_HealthWidget Open] SM_Common_BossHealthBarUI:TryOpenBossHealthWidget, BossHealthBar_Decorator is nil")
      self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
    end
    self.bBossHealthWidgetOpen = true
  end
  return true
end

function SM_Common_BossHealthBarUI:CloseBossHealthWidget()
  if not self.bBossHealthWidgetOpen then
    return
  end
  local DecoratorSystem = self:GetSubModuleSystem("BossHealthBar_Decorator")
  if DecoratorSystem then
    DecoratorSystem:StopCurBossDecorator()
  end
  self.ViewModel:CloseWidget("UMG_Boss_HealthWidget")
  self.bBossHealthWidgetOpen = false
  _SP.Logger.Log("[UMG_Boss_HealthWidget Open] SM_Common_BossHealthBarUI:CloseBossHealthWidget, Close BossHealthWidget Success")
end

function SM_Common_BossHealthBarUI:OpenAshleyBossWarBossHealthWidget()
  local AshleyBossWarHealthWidgetSystem = self:GetSubModuleSystem("AshleyBossHealthWidgetSystem")
  if AshleyBossWarHealthWidgetSystem then
    AshleyBossWarHealthWidgetSystem:RequestAshleyBossHealthWidget()
  end
end

function SM_Common_BossHealthBarUI:CloseAshleyBossWarBossHealthWidget()
  local AshleyBossWarHealthWidgetSystem = self:GetSubModuleSystem("AshleyBossHealthWidgetSystem")
  if AshleyBossWarHealthWidgetSystem then
    AshleyBossWarHealthWidgetSystem:DestroyUILoaderHandleWidget()
  end
end

function SM_Common_BossHealthBarUI:GetBossHealthBarWidgetController()
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_Boss_HealthWidget")
  return Controller
end

function SM_Common_BossHealthBarUI:NeedAutoTickSystem()
  return true
end

return SM_Common_BossHealthBarUI
