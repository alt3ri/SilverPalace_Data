local s_CSM_QTE_Entry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_QTE_Entry:OpenQTE(QTEType)
  if not QTEType then
    _SP.Logger.LogWarn("s_CSM_QTE_Ashely:QTEType is nil")
    return
  end
  self:OpenQTEEntry(QTEType)
end

function s_CSM_QTE_Entry:CloseQTE()
  self.ParentSubModule:CloseWidget("UMG_QTE_Main")
end

function s_CSM_QTE_Entry:OnConstruct(waitingList)
  self.OnQTEPercentChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnQTEPress = _SP.DeclarationUtil.LuaDelegate()
  self.OnQTEVisibilityChange = _SP.DeclarationUtil.LuaDelegate()
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self._lastQTEButtonVisibility = false
  self._lastQTEPress = 0
end

function s_CSM_QTE_Entry:OnInitialize(waitingList)
  self.QTEType = self.ParentSubModule.SubModuleConfig.QTEType
end

function s_CSM_QTE_Entry:OnInitializeNetworkData(waitingList)
end

function s_CSM_QTE_Entry:OnCoreTick()
  local battlefield_ashleyboss = self.ParentSubModule:GetOtherSubModule("BattleFieldModule"):GetCurrentBattleField()
  if nil ~= battlefield_ashleyboss and battlefield_ashleyboss.GetIsExecutedBtnVisible then
    local QTEButtonVisibility = battlefield_ashleyboss:GetIsExecutedBtnVisible()
    if QTEButtonVisibility ~= self._lastQTEButtonVisibility then
      self.OnQTEVisibilityChange:ExecuteIfBind(QTEButtonVisibility)
      self._lastQTEButtonVisibility = QTEButtonVisibility
    end
    self._QTEPress = battlefield_ashleyboss:GetExecuteBeParriedPercentage()
    self.OnQTEPercentChange:ExecuteIfBind(self._QTEPress)
    if self._lastQTEPress < self._QTEPress then
      self.OnQTEPress:ExecuteIfBind()
    end
    self._lastQTEPress = self._QTEPress
  end
end

function s_CSM_QTE_Entry:OnEnterWorldState(fromState, toState)
  if UE.EWorldState.EWS_Fight ~= toState then
    self.OnQTEVisibilityChange:ExecuteIfBind(false)
    self._lastQTEButtonVisibility = false
  end
end

function s_CSM_QTE_Entry:OnActive()
end

function s_CSM_QTE_Entry:OnClear(waitingList)
end

function s_CSM_QTE_Entry:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
end

function s_CSM_QTE_Entry:GetLastQTEButtonVisibility()
  return self._lastQTEButtonVisibility
end

function s_CSM_QTE_Entry:OpenQTEEntry(QTEType)
  self.ParentSubModule:OpenWidget("UMG_QTE_Main")
  local Widget_Lua = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_QTE_Main")
  local WidgetName = ""
  local SlotName = ""
  if QTEType == self.QTEType.Ashely then
    WidgetName = "UMG_QTE_Ashely_Item"
    SlotName = "CP_AshelyQTE_Slot"
  end
  Widget_Lua:SetData(WidgetName, SlotName)
end

return s_CSM_QTE_Entry
