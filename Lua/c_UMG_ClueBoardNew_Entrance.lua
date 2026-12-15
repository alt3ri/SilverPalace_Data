local c_UMG_ClueBoardNew_Entrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ENTRANCE_INPUT_LOCK_TAG = "UMG_ClueBoardNew_Entrance"

function c_UMG_ClueBoardNew_Entrance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.OnCoreTickHandle = nil
  self._bInputLocked = nil
  self.PreEnterTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.PreEnterTimer:Bind(self, self._OnPreEnterTimeout)
end

function c_UMG_ClueBoardNew_Entrance:OnUnInitialize()
  self:_RestoreInput()
  self:_StopPreEnterTimer()
end

function c_UMG_ClueBoardNew_Entrance:OnShow()
  if not self.WidgetBP or not self.WidgetBP.Panel_In then
    return
  end
  self:_BlockInput()
  self:PlayUserWidgetAnimation({
    WidgetBP = self.WidgetBP,
    AnimationName = "Panel_In",
    EventName = "UMG_ClueBoardNew_Entrance_Panel_In_OnAnimationEnd",
    bForcePlay = true,
    AnimationParams = {NumLoopsToPlay = 1, PlayMode = 0}
  })
  local animEndTime = self.WidgetBP.Panel_In:GetEndTime()
  local preEnterDelay = math.max(0, animEndTime - 0.1)
  self.PreEnterTimer:Start(false, preEnterDelay)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_ClueBoardNew_Entrance:OnHidden()
  self:_RestoreInput()
  self:_StopPreEnterTimer()
end

function c_UMG_ClueBoardNew_Entrance:OnCoreTick(DeltaTime)
  if self.PreEnterTimer and self.PreEnterTimer.IsStart and self.PreEnterTimer:IsStart() then
    self.PreEnterTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_ClueBoardNew_Entrance:UMG_ClueBoardNew_Entrance_Panel_In_OnAnimationEnd()
  self.ParentSubModule:CloseWidget("UMG_ClueBoardNew_Entrance")
  self:_OnPreEnterTimeout()
end

function c_UMG_ClueBoardNew_Entrance:_OnPreEnterTimeout()
  self:_StopPreEnterTimer()
  local caseID = self.ParentSubModule:GetCurrentCaseID()
  self.ParentSubModule:EnterClueBoard(caseID)
end

function c_UMG_ClueBoardNew_Entrance:_StopPreEnterTimer()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.PreEnterTimer then
    self.PreEnterTimer:Reset()
  end
end

function c_UMG_ClueBoardNew_Entrance:_BlockInput()
  if self._bInputLocked then
    return
  end
  self._bInputLocked = true
  _SP.UIManager:DisableInput(ENTRANCE_INPUT_LOCK_TAG)
end

function c_UMG_ClueBoardNew_Entrance:_RestoreInput()
  if not self._bInputLocked then
    return
  end
  self._bInputLocked = nil
  _SP.UIManager:EnableInput(ENTRANCE_INPUT_LOCK_TAG)
end

return c_UMG_ClueBoardNew_Entrance
