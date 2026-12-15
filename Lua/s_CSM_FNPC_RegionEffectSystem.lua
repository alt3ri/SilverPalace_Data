local s_CSM_FNPC_RegionEffectSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FNPC_RegionEffectSystem:OnConstruct()
  self.InnerFNpcID = 0
  self.NpcEffectData = {}
  self.ActivedFNpcDatas = {}
  self.SystemNameIndex = -1
  self.OnCharacterTransformUpdateHandle = nil
  self.RawFunctionalNPCRegionEffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCRegionEffect)
  self.RawFunctionalNPCTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable)
  for _, Data in pairs(self.RawFunctionalNPCRegionEffectTable) do
    if nil == self.NpcEffectData[Data.Type] then
      self.NpcEffectData[Data.Type] = {}
    end
    self.NpcEffectData[Data.Type][Data.TemplateID] = Data
  end
  self.DrawDebugLine = false
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_FNPC_RegionEffectSystem:OnInitialize()
  self.ParentSubModule.SubSystems.FunctionalNPC.FunctionalNPCInstanceStateChange:Register(self, self.OnInstanceStateChange)
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if not self.RoleManagerSubModule then
    _SP.Logger.LogWarn("s_CSM_LP_TeleportPoint OnInitialize RoleManagerSubModule is nil")
  end
  local TransmitSubModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
  if TransmitSubModule then
    local TransmitSystem = TransmitSubModule:GetSubModuleSystem("TransmitSystem")
    if TransmitSystem then
      self.OnTransmitFinishWithDataHandle = TransmitSystem:RegisterOnTransmitFinishWithData(self, self.OnTransmitFinish)
    else
      _SP.Logger.LogWarn("s_CSM_FNPC_RegionEffectSystem OnInitialize TransmitSystem is nil")
    end
  else
    _SP.Logger.LogWarn("s_CSM_FNPC_RegionEffectSystem OnInitialize TransmitSubModule is nil")
  end
end

function s_CSM_FNPC_RegionEffectSystem:OnUnInitialize()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  if self.OnTransmitFinishWithDataHandle then
    local TransmitSubModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
    if TransmitSubModule then
      local TransmitSystem = TransmitSubModule:GetSubModuleSystem("TransmitSystem")
      if TransmitSystem then
        TransmitSystem:UnRegisterOnTransmitFinishWithData(self.OnTransmitFinishWithDataHandle)
        self.OnTransmitFinishWithDataHandle = nil
      else
        _SP.Logger.LogWarn("s_CSM_FNPC_RegionEffectSystem OnInitialize TransmitSystem is nil")
      end
    else
      _SP.Logger.LogWarn("s_CSM_FNPC_RegionEffectSystem OnInitialize TransmitSubModule is nil")
    end
  end
  self.ActivedFNpcDatas = nil
  self.RawFunctionalNPCTable = nil
  self.RawFunctionalNPCRegionEffectTable = nil
  self.NpcEffectData = nil
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  self.RoleManagerSubModule = nil
end

function s_CSM_FNPC_RegionEffectSystem:OnInstanceStateChange(InstanceState, InstanceIDs)
  for _, id in pairs(InstanceIDs) do
    local NpcData = self.RawFunctionalNPCTable[id]
    if NpcData then
      if InstanceState == UE.ESPLEInstancesState.Active then
        if self.NpcEffectData[NpcData.Type] and self.NpcEffectData[NpcData.Type][NpcData.TemplateID] then
          self.ActivedFNpcDatas[id] = true
        end
      else
        self.ActivedFNpcDatas[id] = nil
      end
    end
  end
  if not _SP.SPUtil.TableIsEmpty(self.ActivedFNpcDatas) and not self.OnCharacterTransformUpdateHandle then
    self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if nil ~= self.WorldRegionModule then
      self.OnCharacterTransformUpdateHandle = self.WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
    end
  elseif _SP.SPUtil.TableIsEmpty(self.ActivedFNpcDatas) and self.OnCharacterTransformUpdateHandle then
    self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if nil ~= self.WorldRegionModule then
      self.WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
      self.OnCharacterTransformUpdateHandle = nil
    end
  end
end

function s_CSM_FNPC_RegionEffectSystem:OnCharacterTransformUpdate(InTransform)
end

function s_CSM_FNPC_RegionEffectSystem:OnTransmitFinish(data)
  self.InnerFNpcID = 0
  if data and data.reqType and data.transmitID and 1 == data.reqType then
    local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
    if nil == LocationPointModule then
      _SP.Logger.LogError(string.format("s_CSM_FNPC_RegionEffectSystem:OnTransmitFinish, LocationPointModule is nil"))
      return
    end
    local FunctionNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, data.transmitID)
    if FunctionNPCData and FunctionNPCData.Type == _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.TeleportPoint and not LocationPointModule:IsDefaultTeleportPoint(FunctionNPCData.TemplateID) then
      local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
      if nil ~= PlayerDetailDataModule then
        _SP.Logger.Log("s_CSM_FNPC_RegionEffectSystem:OnTransmitFinish: PlayerDetailDataModule:TryHealAllCharacter()")
        PlayerDetailDataModule:TryHealAllCharacter()
      end
    end
  end
end

function s_CSM_FNPC_RegionEffectSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
end

function s_CSM_FNPC_RegionEffectSystem:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  if not self.RoleManagerSubModule or self.ActivedFNpcDatas == {} then
    return
  end
  local FunctionalNPC = self:GetSubModuleOtherSystem("FunctionalNPC")
  if not FunctionalNPC then
    return
  end
  local X, Y, Z = self.RoleManagerSubModule:GetCharacterLocation()
  local PlayerLocation = _SP.BaseType.FVector:new(X, Y, Z)
  for id, v in pairs(self.ActivedFNpcDatas) do
    local NPCData = FunctionalNPC.RawFunctionalNPCTable[id]
    if NPCData then
      local EffectData = self.NpcEffectData[NPCData.Type][NPCData.TemplateID]
      if EffectData and (PlayerLocation.z <= NPCData.Position.z + EffectData.Height and PlayerLocation.z >= NPCData.Position.z or PlayerLocation.z >= NPCData.Position.z - EffectData.Height and PlayerLocation.z <= NPCData.Position.z) then
        local Dis = (PlayerLocation - NPCData.Position):length()
        if Dis <= EffectData.Radius then
          if NPCData.Type == _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.TeleportPoint then
            if self.InnerFNpcID ~= id and self.ParentSubModule:IsTeleportPointUnlocked(id) then
              self:CallEffect(EffectData.EffectType)
              self.InnerFNpcID = id
            end
          else
            if self.InnerFNpcID ~= id then
              self:CallEffect(EffectData.EffectType)
            end
            self.InnerFNpcID = id
          end
          return
        end
      end
    end
  end
  self.InnerFNpcID = 0
  if self.DrawDebugLine then
    self:DrawDebug()
  end
end

function s_CSM_FNPC_RegionEffectSystem:CallEffect(EffectType)
  if EffectType == _SP.DataManager.DataEnumTypeConfig.RegionEffectType.RecoverAndRevive then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil ~= PlayerDetailDataModule then
      _SP.Logger.Log("s_CSM_FNPC_RegionEffectSystem:CallEffect: PlayerDetailDataModule:TryHealAllCharacter()")
      PlayerDetailDataModule:TryHealAllCharacter()
    end
  end
end

function s_CSM_FNPC_RegionEffectSystem:DrawDebug()
  for id, v in pairs(self.ActivedFNpcDatas) do
    local NPCData = self.RawFunctionalNPCTable[id]
    if NPCData then
      local EffectData = self.NpcEffectData[NPCData.Type][NPCData.TemplateID]
      UE.UKismetSystemLibrary.DrawDebugCylinder(_SP.GetWorld(), UE.FVector(NPCData.Position.x, NPCData.Position.y, NPCData.Position.z), UE.FVector(NPCData.Position.x, NPCData.Position.y, NPCData.Position.z + EffectData.Height), EffectData.Radius, 12, _SP.UIUtil.HexToFLinearColor("#FFFFFFFF"), 0.5)
    end
  end
end

return s_CSM_FNPC_RegionEffectSystem
