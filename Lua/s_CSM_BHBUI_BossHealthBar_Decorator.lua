local s_CSM_BHBUI_BossHealthBar_Decorator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BHBUI_BossHealthBar_Decorator:OnConstruct(waitingList)
  self.UILoadHandle = nil
  self.DecoratorControllerID = nil
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OnInitialize(waitingList)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType.C_BossHealthBarTable)
  self.BossHealthBar_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Boss_HealthWidget")
  self.TimeOfOpenWidget = 3
  self.Timer_OpenWidget = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_OpenWidget:Bind(self, self.OpenHealthWidget)
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OnUnInitialize()
  self:ReleaseUILoaderHandle()
  _SP.DataManager:UnLoadTable(_SP.DataManager.DBConfig.TableType.C_BossHealthBarTable)
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OnActive()
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OnClear(waitingList)
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OnCoreTick(DeltaTime)
  self.Timer_OpenWidget:TickEvent(DeltaTime)
end

function s_CSM_BHBUI_BossHealthBar_Decorator:TrySetCurBossDecorator(InstanceID)
  local BattleMonsterModule = self:GetOtherSubModule("BattleMonsterSubModule")
  self:RemoveBossHealthDecorator()
  if not (BattleMonsterModule and InstanceID) or InstanceID <= 0 then
    _SP.Logger.Log("[UMG_Boss_HealthWidget Open] s_CSM_BHBUI_BossHealthBar_Decorator TrySetCurBossDecorator failed 1")
    self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
    return
  end
  local StyleID = tonumber(BattleMonsterModule:GetHealthBarStyleIDByInstanceID(InstanceID))
  if not StyleID or StyleID <= 0 then
    _SP.Logger.Log("[UMG_Boss_HealthWidget Open] s_CSM_BHBUI_BossHealthBar_Decorator TrySetCurBossDecorator success")
    self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
  elseif not self:SetDecoratorWidgetByID(StyleID) then
    _SP.Logger.Log("[UMG_Boss_HealthWidget Open] s_CSM_BHBUI_BossHealthBar_Decorator TrySetCurBossDecorator failed 2")
    self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
  end
end

function s_CSM_BHBUI_BossHealthBar_Decorator:SetDecoratorWidgetByID(InStyleID)
  self:ReleaseUILoaderHandle()
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BossHealthBarTable, InStyleID)
  if not Config or not Config.BPPath then
    _SP.Logger.LogCfgError("C_BossHealthBarTable", InStyleID, nil, "C_BossHealthBarTable StyleID:%s not found", tostring(InStyleID))
    return false
  end
  local LuaFile = self.SubModuleConfig.DecoratorControllerPathMap[InStyleID] or self.SubModuleConfig.BaseDecoratorControllerPath
  local WidgetInfo = self.SubModuleConfig.BaseDecoratorWidgetInfo
  WidgetInfo.WidgetPath = Config.BPPath
  WidgetInfo.LuaFile = LuaFile
  local WidgetInfoList = {WidgetInfo}
  self.UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoList, self.ParentSubModule, "s_CSM_BHBUI_BossHealthBar_Decorator")
  if not self.UILoadHandle then
    _SP.Logger.LogWarn("s_CSM_BHBUI_BossHealthBar_Decorator:SetDecoratorWidgetByID - RequestUILoadHandle failed StyleID:%s", tostring(InStyleID))
    return false
  end
  _SP.Logger.Log("s_CSM_BHBUI_BossHealthBar_Decorator:SetDecoratorWidgetByID StyleID is", tostring(InStyleID))
  self.UILoadHandle:BindWidgetCreatedEvent(self, self.OnDecoratorWidgetCreated)
  self.UILoadHandle:LoadWidget()
  self.UILoadHandle:CreateWidget()
  self.Timer_OpenWidget:Start(false, self.TimeOfOpenWidget)
  return true
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OnDecoratorWidgetCreated(ControllerIDList)
  self.Timer_OpenWidget:Reset()
  if not ControllerIDList or not ControllerIDList[1] then
    _SP.Logger.Log("[UMG_Boss_HealthWidget Open] s_CSM_BHBUI_BossHealthBar_Decorator OnDecoratorWidgetCreated failed")
    self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
    return
  end
  local ControllerID = ControllerIDList[1]
  self.DecoratorControllerID = ControllerID
  local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  if Widget and self.BossHealthBar_Lua then
    self.BossHealthBar_Lua:AddBossHealthDecorator(Widget)
  end
  self.ViewModel:OpenWidgetByID(ControllerID)
  self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
  _SP.Logger.Log("[UMG_Boss_HealthWidget Open] s_CSM_BHBUI_BossHealthBar_Decorator OnDecoratorWidgetCreated success")
end

function s_CSM_BHBUI_BossHealthBar_Decorator:RemoveBossHealthDecorator()
  self.Timer_OpenWidget:Reset()
  if self.DecoratorControllerID then
    self.ViewModel:CloseWidgetByID(self.DecoratorControllerID)
  end
  if self.BossHealthBar_Lua then
    self.BossHealthBar_Lua:RemoveBossHealthDecorator()
  end
  self:ReleaseUILoaderHandle()
end

function s_CSM_BHBUI_BossHealthBar_Decorator:OpenHealthWidget()
  self.ViewModel:OpenWidget("UMG_Boss_HealthWidget")
end

function s_CSM_BHBUI_BossHealthBar_Decorator:ReleaseUILoaderHandle()
  self.Timer_OpenWidget:Reset()
  if self.UILoadHandle then
    self.UILoadHandle:ReleaseAll()
    self.UILoadHandle = nil
    self.DecoratorControllerID = nil
  end
end

function s_CSM_BHBUI_BossHealthBar_Decorator:StopCurBossDecorator()
  self.Timer_OpenWidget:Reset()
  self:ReleaseUILoaderHandle()
end

return s_CSM_BHBUI_BossHealthBar_Decorator
