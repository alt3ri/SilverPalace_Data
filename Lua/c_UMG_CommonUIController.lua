local c_UMG_CommonUIController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CommonUIController:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ReactorTipsRender = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
end

function c_UMG_CommonUIController:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
end

function c_UMG_CommonUIController:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function c_UMG_CommonUIController:ShowByWorldState(WorldState)
  if not self.WidgetBP then
    _SP.Logger.LogWarn("c_UMG_CommonUIController:ShowByWorldState self.WidgetBP is nil")
    return
  end
  local listShowCanvas = self.ParentSubModule.SubSystems.CommonUIControl:GetShowCanvasList()
  for name, v in pairs(listShowCanvas) do
    local canvasName = "CanvasPanel_" .. name
    local visible = 1 == v.showTbl[WorldState]
    if self.WidgetBP[canvasName] then
      self.WidgetBP[canvasName]:SetVisibility(visible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_CommonUIController:OnLeaveWorldState(fromState, toState)
end

function c_UMG_CommonUIController:OnShow()
end

function c_UMG_CommonUIController:OnHidden()
end

return c_UMG_CommonUIController
