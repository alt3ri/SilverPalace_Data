local s_CSM_WR_TransmitSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WR_TransmitSystem:OnConstruct()
  self.bTransmitting = false
  self.TransmitFinishHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTransmitFinish, self, self.OnTransmitFinish)
  self.bDebugUseNewTransmit = false
  self.bInTick = false
  self.TransmittingUseTime = -1
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.Timer = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer:Bind(self, self.OnTimerTick)
  self.Timer:Start(true, 1)
  self.bDebugHLODTest = false
end

function s_CSM_WR_TransmitSystem:OnInitialize()
end

function s_CSM_WR_TransmitSystem:OnCoreTick(DeltaTime)
  self.Timer:TickEvent(DeltaTime)
end

function s_CSM_WR_TransmitSystem:OnTimerTick()
  if self.TransmittingUseTime > 0 then
    _SP.UIManager:HideToastWidget()
    _SP.UIManager:ShowToastWidget("Transmitting : " .. self.TransmittingUseTime)
    self.TransmittingUseTime = self.TransmittingUseTime - 1
  elseif 0 == self.TransmittingUseTime then
    _SP.UIManager:ShowToastWidget("TransmittingFinish")
    self.TransmittingUseTime = -1
  end
end

function s_CSM_WR_TransmitSystem:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.TransmitFinishHandle)
  self.TransmitFinishHandle = nil
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
end

function s_CSM_WR_TransmitSystem:TransmitTo(Transform)
  if self.bTransmitting then
    _SP.Logger.LogWarn("s_CSM_WR_TransmitSystem:TransmitTo is transmitting")
    return false
  end
  local WorldRegionSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if nil == WorldRegionSystem then
    _SP.Logger.LogWarn("s_CSM_WR_TransmitSystem:TransmitTo USPWorldRegionSystem is nil")
    return false
  end
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.LoadTransmit)
  self.bTransmitting = true
  WorldRegionSystem:TransmitTo(Transform)
  return true
end

function s_CSM_WR_TransmitSystem:DebugTransmit(Transform)
end

function s_CSM_WR_TransmitSystem:DebugHLODTest()
  self.bDebugHLODTest = not self.bDebugHLODTest
  if self.bDebugHLODTest then
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if WorldRegionSystemUE then
      local Config = UE.FSPDebugCameraBoneOverrideConfig()
      Config.bSocketOffsetOverride = true
      Config.bTargetOffsetOverride = false
      Config.bActorOffsetOverride = true
      Config.bSpringArmLengthOverride = true
      Config.bCameraFOVOverride = false
      Config.SpringArmLength = 80
      Config.ActorOffset = UE.FVector(0, 0, -80)
      Config.TargetOffset = UE.FVector(0, 0, 0)
      Config.SocketOffset = UE.FVector(0, 0, 0)
      UE.UPCameraEditorUtilFunctionLibrary.SPCameraEditorUtil_ForceSetBoneInfo(WorldRegionSystemUE, Config)
    end
  else
    local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
    if WorldRegionSystemUE then
      UE.UPCameraEditorUtilFunctionLibrary.SPCameraEditorUtil_RemoveForceSetBoneInfo(WorldRegionSystemUE)
    end
  end
end

function s_CSM_WR_TransmitSystem:OnTransmitFinish()
  self.bTransmitting = false
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
  self.TransmittingUseTime = -1
end

return s_CSM_WR_TransmitSystem
