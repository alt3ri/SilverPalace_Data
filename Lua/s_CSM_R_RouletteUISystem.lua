local s_CSM_R_RouletteUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_R_RouletteUISystem:OnConstruct(waitingList)
  self.OnSelectChangeHandle = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_R_RouletteUISystem:OnInitialize(waitingList)
end

function s_CSM_R_RouletteUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_R_RouletteUISystem:OnActive()
end

function s_CSM_R_RouletteUISystem:OnClear(waitingList)
end

function s_CSM_R_RouletteUISystem:OnUnInitialize()
end

function s_CSM_R_RouletteUISystem:OnCoreTick(DeltaTime)
end

function s_CSM_R_RouletteUISystem:OpenWidget()
  self.ViewModel:OpenWidget("UMG_Roulette_Main")
end

function s_CSM_R_RouletteUISystem:CloseWidget()
  self.ViewModel:CloseWidget("UMG_Roulette_Main")
end

function s_CSM_R_RouletteUISystem:OnInputDeviceChanged(DeviceType)
end

function s_CSM_R_RouletteUISystem:ComputeAngleChange(Angle)
end

function s_CSM_R_RouletteUISystem:SelectChangeAnimation(NewIndex, OldIndex)
  self.StateTable[NewIndex].bIsForward = true
  self.StateTable[NewIndex].bIsPlaying = true
  self.StateTable[OldIndex].bIsForward = false
  self.StateTable[OldIndex].bIsPlaying = true
end

return s_CSM_R_RouletteUISystem
