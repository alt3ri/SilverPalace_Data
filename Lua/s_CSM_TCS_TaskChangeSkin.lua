local s_CSM_TCS_TaskChangeSkin = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TCS_TaskChangeSkin:OnConstruct()
  local taskSubModule = self:GetOtherSubModule("GameTaskSystem")
  if nil ~= taskSubModule then
    self.TaskInfoSystem = taskSubModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= self.TaskInfoSystem then
      self.Handler_Create = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.ProcessEventStart)
      self.Handler_Destroy = self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.ProcessEventEnd)
    end
  end
  self.GameplaySysDisp = self:GetOtherSubModule("GameplaySystemDispatcher")
  if nil ~= self.GameplaySysDisp then
    self.GameplaySysHandle = self.GameplaySysDisp:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_TaskChangeSkin)
    self.GameplaySysHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySysHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySysHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  self.PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= self.PDDModule then
    self.Handler_TeamChange = self.PDDModule:RegisterOnTmpTeamCharacterChange(self, self.OnTempTeamChange)
  end
  self.SystemType = _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType
  self.ChangeSkinFlag = false
  self.Handle_ChangeSkin = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeroSkinChanged, self, self.CPPCallBack_HeroSkinChanged)
  self.Handle_ChangeSkinFailed = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnHeroSkinChangeFailed, self, self.CPPCallBack_HeroSkinChangeFailed)
end

function s_CSM_TCS_TaskChangeSkin:OnInitialize()
  self.TaskChangeSkinRecord = nil
  self.ChangeSkinTimer = 3
  self.ChangeSkinTimer_handler = _SP.DeclarationUtil.LuaTimerEvent()
  self.ChangeSkinTimer_handler:Bind(self, self.ChangeSkinTimeoutReset)
end

function s_CSM_TCS_TaskChangeSkin:OnCoreTick(DeltaTime)
  self.ChangeSkinTimer_handler:TickEvent(DeltaTime)
end

function s_CSM_TCS_TaskChangeSkin:OnUnInitialize()
  if self.Handler_TeamChange ~= nil then
    if nil ~= self.PDDModule then
      self.PDDModule:UnRegisterOnTmpTeamCharacterChange(self.Handler_TeamChange)
      self.PDDModule = nil
    end
    self.Handler_TeamChange = nil
  end
  if nil ~= self.GameplaySysDisp then
    self.GameplaySysDisp:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_TaskChangeSkin)
    self.GameplaySysHandle = nil
    self.GameplaySysDisp = nil
  end
  if nil ~= self.TaskInfoSystem and nil ~= self.Handler_Create then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.Handler_Create)
    self.Handler_Create = nil
  end
  if nil ~= self.TaskInfoSystem and nil ~= self.Handler_Destroy then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.Handler_Destroy)
    self.Handler_Destroy = nil
  end
  if nil ~= self.Handle_ChangeSkin then
    _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_ChangeSkin)
    self.Handle_ChangeSkin = nil
  end
  if nil ~= self.Handle_ChangeSkinFailed then
    _SP.CppEventCenter:UnRegisterCppEvent(self.Handle_ChangeSkinFailed)
    self.Handle_ChangeSkinFailed = nil
  end
  self.TaskInfoSystem = nil
end

function s_CSM_TCS_TaskChangeSkin:ProcessEventStart(ConfigData)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule or WorldRegionModule:GetWorldID() ~= ConfigData.MapID then
    return
  end
  if ConfigData.SystemType == self.SystemType.TaskChangeSkin then
    local eventID = self:GetPersistentID(ConfigData)
    if nil ~= self.GameplaySysDisp and nil ~= eventID and nil == self.TaskChangeSkinRecord and nil ~= tonumber(ConfigData.ObjectParam) then
      _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] ProcessEventStart Skin Change Begin", tostring(eventID))
      local bShowFadeIn = true
      if nil ~= ConfigData.ObjectParam2 and tonumber(ConfigData.ObjectParam2) > 0 then
        bShowFadeIn = false
        _SP.Logger.LogWithGFrameNumber("s_CSM_TCS_TaskChangeSkin: NO Fade in.")
      end
      local param = {
        EventType = self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin,
        EventID = eventID,
        ShowFadeIn = bShowFadeIn
      }
      self.TaskChangeSkinRecord = {
        ConfigData = ConfigData,
        ChangePawnData = {}
      }
      self.GameplaySysDisp:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_TaskChangeSkin, param)
    else
      _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] ProcessEventStart Error", tostring(eventID))
    end
  end
end

function s_CSM_TCS_TaskChangeSkin:ProcessEventEnd(ConfigData, bFromUnInitialize)
  if ConfigData.SystemType == self.SystemType.TaskChangeSkin then
    local eventID = self:GetPersistentID(ConfigData)
    if self.GameplaySysDisp ~= nil and nil ~= eventID and nil ~= self.TaskChangeSkinRecord then
      _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] ProcessEventEnd Skin Change Reset", tostring(eventID))
      local param = {
        EventType = self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin_Reset,
        EventID = eventID
      }
      self.GameplaySysDisp:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.SFT_TaskChangeSkin, param)
    else
      _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] ProcessEventEnd Error", tostring(eventID))
    end
  end
end

function s_CSM_TCS_TaskChangeSkin:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  if nil ~= Params[1] and Params[1].ShowFadeIn then
    OutActivePrepareParams.FadeInDuration = 0.2
  else
    OutActivePrepareParams.FadeInDuration = 0
  end
  OutActivePrepareParams.PlayFadeIn = true
end

function s_CSM_TCS_TaskChangeSkin:OnGameSystemActiveStart(Params)
  self.ChangeSkinFlag = true
  if self.RoleManagerSubModule ~= nil and nil ~= Params[1] then
    local sfc_Params = Params[1]
    local eventRecord = self.TaskChangeSkinRecord
    local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil ~= PlayerDetailModule and nil ~= eventRecord and nil ~= eventRecord.ChangePawnData then
      local applySkinRet = false
      self.ChangeSkinTimer_handler:Start(false, self.ChangeSkinTimer)
      if sfc_Params.EventType == self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin then
        local pawnData = {}
        pawnData.EventType = self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin
        pawnData.PawnID = math.tointeger(PlayerDetailModule:GetCurrentMainRoleIDInTeam())
        pawnData.SkinIndex = math.tointeger(eventRecord.ConfigData.ObjectParam)
        eventRecord.ChangePawnData[pawnData.PawnID] = pawnData
        applySkinRet = self.RoleManagerSubModule:ApplyCharacterSkin(pawnData.PawnID, pawnData.SkinIndex)
        if applySkinRet then
          _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] OnGameSystemActiveStart Skin Change PawnID =[%s], SkinIdx = [%s]", tostring(sfc_Params.EventID), tostring(pawnData.PawnID), tostring(pawnData.SkinIndex))
        else
          _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin OnGameSystemActiveStart Character not Find", tostring(pawnData.PawnID))
        end
      elseif sfc_Params.EventType == self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin_Reset then
        local curTeamMembers = self.PDDModule:GetCurrentTeamCharacterCIDsConst()
        for _, pawnData in pairs(eventRecord.ChangePawnData) do
          pawnData.EventType = self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin_Reset
          for slot, charID in ipairs(curTeamMembers) do
            if charID == pawnData.PawnID then
              local ret = self.RoleManagerSubModule:ResetCharacterSkin(pawnData.PawnID)
              if ret then
                applySkinRet = ret
                _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] OnGameSystemActiveStart Reset Skin PawnID =[%s], SkinIdx = [%s]", tostring(sfc_Params.EventID), tostring(pawnData.PawnID), tostring(pawnData.SkinIndex))
              else
                _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin OnGameSystemActiveStart Reset Character not Find", tostring(pawnData.PawnID))
              end
            end
          end
        end
      end
      if not applySkinRet then
        _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin OnGameSystemActiveStart Failed TryExit")
        self:ExitGameSystemController()
      end
    else
      self:ExitGameSystemController()
    end
  else
    self:ExitGameSystemController()
    _SP.Logger.LogError("s_CSM_TCS_TaskChangeSkin:OnGameSystemActiveStart Fail.")
  end
end

function s_CSM_TCS_TaskChangeSkin:CPPCallBack_HeroSkinChanged(Param)
  local pawnID, skinIdx = self:ParseParam(Param)
  if self.TaskChangeSkinRecord ~= nil and nil ~= self.TaskChangeSkinRecord.ChangePawnData and nil ~= self.TaskChangeSkinRecord.ChangePawnData[pawnID] then
    local result = false
    local bBlockSpecialAction = false
    local changePawnData = self.TaskChangeSkinRecord.ChangePawnData[pawnID]
    local pawnDefaultSkin = self.RoleManagerSubModule:GetCharacterDefaultSkin(pawnID)
    if pawnDefaultSkin < 0 then
      pawnDefaultSkin = self.PDDModule.SubModuleConfig.SP_CHARACTER_DEFAULT_SKIN_ID
    end
    if skinIdx == pawnDefaultSkin and changePawnData.EventType == self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin_Reset then
      result = true
    elseif changePawnData.SkinIndex == skinIdx and changePawnData.EventType == self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin then
      bBlockSpecialAction = true
      result = true
    end
    _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin:CPPCallBack_HeroSkinChanged ", tostring(pawnID), tostring(skinIdx))
    if true == result then
      if nil ~= self.RoleManagerSubModule then
        self.RoleManagerSubModule:DisableCharacterSpecialAction(bBlockSpecialAction)
      end
      _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin:CPPCallBack_HeroSkinChanged Begin Exit")
      self:ExitGameSystemController()
    end
  end
  _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin:CPPCallBack_HeroSkinChanged Finished")
end

function s_CSM_TCS_TaskChangeSkin:CPPCallBack_HeroSkinChangeFailed(Param)
  local pawnID, skinIdx = self:ParseParam(Param)
  _SP.Logger.LogError("s_CSM_TCS_TaskChangeSkin:HeroSkinChangeFailed ", tostring(pawnID), tostring(skinIdx))
  if self.RoleManagerSubModule ~= nil then
    self.RoleManagerSubModule:DisableCharacterSpecialAction(false)
  end
  self.TaskChangeSkinRecord = nil
  self:ExitGameSystemController()
end

function s_CSM_TCS_TaskChangeSkin:ChangeSkinTimeoutReset()
  _SP.Logger.LogError("s_CSM_TCS_TaskChangeSkin:ChangeSkinTimeoutReset")
  if self.RoleManagerSubModule ~= nil then
    self.RoleManagerSubModule:DisableCharacterSpecialAction(false)
  end
  self:ExitGameSystemController()
end

function s_CSM_TCS_TaskChangeSkin:ExitGameSystemController()
  if self.GameplaySysHandle ~= nil and self.ChangeSkinFlag then
    self.GameplaySysHandle:OnSystemActiveFinished({BlinkBlackOut = true})
    self.GameplaySysHandle:TryExit()
  end
end

function s_CSM_TCS_TaskChangeSkin:OnGameSystemDeActiveStart(Param)
  if nil ~= Param[1] and Param[1].EventType == self.ParentSubModule.SubModuleConfig.ChangeSkinType.ChangeSkin_Reset then
    _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin [%s] OnGameSystemDeActiveStart Data Clear.", tostring(Param[1].EventID))
    self.TaskChangeSkinRecord = nil
  end
  self.ChangeSkinTimer_handler:Reset()
  _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin:OnGameSystemDeActiveStart")
  if nil ~= self.GameplaySysHandle then
    self.GameplaySysHandle:OnSystemDeActiveFinished()
  end
  self.ChangeSkinFlag = false
end

function s_CSM_TCS_TaskChangeSkin:OnTempTeamChange(teamInfo)
  _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin:OnTempTeamChange")
  if self.TaskChangeSkinRecord == nil then
    return
  end
  local record = self.TaskChangeSkinRecord.ChangePawnData
  if nil == record then
    return
  end
  if nil ~= record[teamInfo.OldCharacterID] and nil == record[teamInfo.NewCharacterID] then
    record[teamInfo.NewCharacterID] = {
      PawnID = teamInfo.NewCharacterID,
      SkinIndex = record[teamInfo.OldCharacterID].SkinIndex
    }
    if nil ~= self.RoleManagerSubModule then
      _SP.Logger.Log("s_CSM_TCS_TaskChangeSkin:OnTempTeamChange NewCharacter =%s", tostring(teamInfo.NewCharacterID))
      self.RoleManagerSubModule:ApplyCharacterSkin(teamInfo.NewCharacterID, record[teamInfo.OldCharacterID].SkinIndex)
    end
  end
end

function s_CSM_TCS_TaskChangeSkin:GetPersistentID(persistentData)
  if nil == persistentData then
    return nil
  end
  if nil == persistentData.TaskID or nil == persistentData.Index or nil == persistentData.TaskType then
    return nil
  end
  return string.format("%d%02d%02d", math.floor(tonumber(persistentData.TaskID)), math.floor(tonumber(persistentData.TaskType)), math.floor(tonumber(persistentData.Index)))
end

function s_CSM_TCS_TaskChangeSkin:ParseParam(param)
  local pawnID = param >> 32
  local skinIndex = param & 4294967295
  if 4294967295 == skinIndex then
    skinIndex = -1
  end
  return pawnID, skinIndex
end

return s_CSM_TCS_TaskChangeSkin
