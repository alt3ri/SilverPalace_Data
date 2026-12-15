local s_CSM_UIC_CharacterBuff = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_CharacterBuff:OnConstruct(waitingList)
  self.WorldState = nil
  self.BuffAnim = {}
  self.BuffLeftTime = {}
  self.BuffIcon = {}
  self.ActiveState = false
  self.DisableState = false
  self.bBuffWidgetNeedOpen = false
  self.TempBuffList = {}
  self.TempBuffEffectIDMap = {}
end

function s_CSM_UIC_CharacterBuff:OnInitialize(waitingList)
  self.OnEventBuffChanged = _SP.DeclarationUtil.LuaDelegate()
  self.enterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  self:ShowByWorldState(WorldState)
  self.OutsideBuffSubModule = self:GetOtherSubModule("OutsideBuff")
  if self.OutsideBuffSubModule ~= nil then
    self.OnOutsideBuffUpdateHandle = self.OutsideBuffSubModule:RegisterOnOutsideBuffUpdate(self, self.OnEventOutsideBuffChanged)
  end
  self:OnPreLoadBuffIcon()
  self.SystemFunctionProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    WidgetName = "UMG_CharacterBuff",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BuffIcon
  })
  local view_model = self.ParentSubModule:GetViewModel()
  if nil ~= view_model then
    self._buff_controller = view_model:GetWidgetLuaObject("UMG_CharacterBuff")
  else
    _SP.Logger.LogWarn("ViewModel not found !")
  end
end

function s_CSM_UIC_CharacterBuff:OnActive()
  if self.OutsideBuffSubModule ~= nil then
    self.OutsideBuffSubModule:RequestRefreshOutsideBuffData()
  end
end

function s_CSM_UIC_CharacterBuff:OnClear(waitingList)
end

function s_CSM_UIC_CharacterBuff:OnPreLoadBuffIcon()
  local t = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuffUITable)
  if not t then
    return
  end
  for _, v in pairs(t) do
    if t.IconPath then
      _SP.LoadManager:AsyncLoadAsset(v.IconPath, self, self.OnLoadIcon, {
        t.IconPath
      }, "UIController")
    end
  end
end

function s_CSM_UIC_CharacterBuff:OnLoadIcon(DeleID, Object, IconPath, ErrorCode)
  _SP.LoadManager:ReleaseLoadHandle(DeleID)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("s_CSM_UIC_CharacterBuff:OnLoadIcon load failed, IconPath=%s, ErrorCode=%s", tostring(IconPath), tostring(ErrorCode))
    return
  end
  if Object and IconPath then
    self.BuffIcon[IconPath] = Object
  else
    _SP.Logger.LogError("s_CSM_UIC_CharacterBuff:OnLoadIcon Object or IconPath is nil")
  end
end

function s_CSM_UIC_CharacterBuff:OnGetBuffIconByIconPath(IconPath)
  if IconPath and self.BuffIcon[IconPath] then
    return self.BuffIcon[IconPath]
  else
    return nil
  end
end

function s_CSM_UIC_CharacterBuff:OnSetBuffIcon(IconPath, Image)
  if IconPath and Image then
    self.BuffIcon[IconPath] = Image
  end
end

function s_CSM_UIC_CharacterBuff:OnUnInitialize()
  if self.OutsideBuffSubModule ~= nil then
    self.OutsideBuffSubModule:UnRegisterOnOutsideBuffUpdate(self.OnOutsideBuffUpdateHandle)
  end
  self.BuffIcon = {}
end

function s_CSM_UIC_CharacterBuff:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function s_CSM_UIC_CharacterBuff:OnEventOutsideBuffChanged(BuffData)
  if nil == BuffData or nil == BuffData.BuffEffectID then
    return
  end
  if BuffData.IsActive then
    if BuffData.LeftTime > 0 then
      self.BuffLeftTime[BuffData.BuffEffectID] = BuffData.LeftTime
    end
  else
    self.BuffLeftTime[BuffData.BuffEffectID] = nil
    self.BuffAnim[BuffData.BuffEffectID] = nil
  end
end

function s_CSM_UIC_CharacterBuff:OnCoreTick(DeltaTime)
  for BuffEffectID, BuffLifeTime in pairs(self.BuffLeftTime) do
    local updatedLifeTime = BuffLifeTime - DeltaTime
    if updatedLifeTime <= 0 then
      self.BuffLeftTime[BuffEffectID] = nil
    else
      self.BuffLeftTime[BuffEffectID] = updatedLifeTime
    end
  end
  if nil == self.WorldState then
    self:CloseBuffWidget()
    return
  end
  if nil ~= self.OutsideBuffSubModule then
    _SP.SPUtil.ResetTable(self.TempBuffList)
    _SP.SPUtil.ResetTable(self.TempBuffEffectIDMap)
    self.OutsideBuffSubModule:GetBuffDisplayInfo(10, self.TempBuffList)
    for i = #self.TempBuffList, 1, -1 do
      local BuffData = self.TempBuffList[i]
      if nil == BuffData.OutsideBuffData or -1 == BuffData.LifeTime or nil ~= self.BuffLeftTime[BuffData.BuffEffectID] then
        self.TempBuffEffectIDMap[BuffData.BuffEffectID] = true
      else
        table.remove(self.TempBuffList, i)
      end
    end
    for BuffEffectID, _ in pairs(self.BuffAnim) do
      if not self.TempBuffEffectIDMap[BuffEffectID] then
        self.BuffAnim[BuffEffectID] = nil
      end
    end
    if #self.TempBuffList > 0 then
      if self.ActiveState then
        self.bBuffWidgetNeedOpen = true
        self:OpenBuffWidget()
      end
      self.OnEventBuffChanged:ExecuteIfBind(self.TempBuffList)
    else
      self:CloseBuffWidget()
    end
  end
end

function s_CSM_UIC_CharacterBuff:ShowByWorldState(WorldState)
  local showtbl = {
    [UE.EWorldState.EWS_Min] = 0,
    [UE.EWorldState.EWS_Normal] = 1,
    [UE.EWorldState.EWS_Focus] = 0,
    [UE.EWorldState.EWS_Interrogate] = 0,
    [UE.EWorldState.EWS_PreFight] = 0,
    [UE.EWorldState.EWS_Fight] = 1,
    [UE.EWorldState.EWS_PostFight] = 0,
    [UE.EWorldState.EWS_Dialogue] = 0,
    [UE.EWorldState.EWS_Die] = 0,
    [UE.EWorldState.EWS_Max] = 0
  }
  if 1 == showtbl[WorldState] then
    self.WorldState = WorldState
  else
    self.WorldState = nil
  end
end

function s_CSM_UIC_CharacterBuff:GetBuffInfo(BuffEffectID)
  local BuffConfigType = _SP.DataManager.DBConfig.TableType.C_BuffUITable
  local BuffConfig = _SP.DataManager:GetTableRowByID(BuffConfigType, BuffEffectID)
  return BuffConfig
end

function s_CSM_UIC_CharacterBuff:OnSystemFunctionActive(Params)
  self.ActiveState = true
end

function s_CSM_UIC_CharacterBuff:OnSystemFunctionDeActive(Params)
  self.ActiveState = false
  self:CloseBuffWidget()
end

function s_CSM_UIC_CharacterBuff:OnSystemFunctionDisable(Params)
  self.DisableState = true
  self:CloseBuffWidget()
end

function s_CSM_UIC_CharacterBuff:OnSystemFunctionEnable(Params)
  self.DisableState = false
  if self.ActiveState and self.bBuffWidgetNeedOpen then
    self:OpenBuffWidget()
  end
end

function s_CSM_UIC_CharacterBuff:OpenBuffWidget()
  if self.DisableState then
    return
  end
  if self._buff_controller == nil then
    return
  end
  if self._buff_controller.bIsShow then
    return
  end
  self.ParentSubModule:OpenWidget("UMG_CharacterBuff")
end

function s_CSM_UIC_CharacterBuff:CloseBuffWidget()
  self.bBuffWidgetNeedOpen = false
  if self._buff_controller == nil then
    return
  end
  if not self._buff_controller.bIsShow then
    return
  end
  self.ParentSubModule:CloseWidget("UMG_CharacterBuff")
end

return s_CSM_UIC_CharacterBuff
