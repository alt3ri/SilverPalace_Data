local s_BW_EOUI_ExposeObserveUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_EOUI_ExposeObserveUI:OnConstruct(waitingList)
  self.bInObserve = false
  self.bIsObserveFinish = false
  self.OnCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AudioIdTab = {30005}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.C_ExposeMonsterPersonalityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ExposeMonsterPersonalityTable)
  self.C_CharacterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
end

function s_BW_EOUI_ExposeObserveUI:OnInitialize(waitingList)
  self.MainPanel_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BW_EOUI_MainPanel")
  self.FocusBar_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BW_EOUI_FocusBar")
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  if self.ExposeModule then
    self.ExposeLimitSystem = self.ExposeModule:GetSubModuleSystem("ExposeLimit")
    self.ExposeSystem = self.ExposeModule:GetSubModuleSystem("Expose")
    self.OnObserveUIStateChangeHandle = self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange:Register(self, self.OnObserveUIStateChange)
    self.ExposeSystem.Delegate_ObserveTextShow:Bind(self, self.ShowBarrageInfoList)
    self.OnProgressReachMaxHandle = self.ExposeSystem.MultiCastDelegate_OnProgressReachMax:Register(self, self.OnProgressReachMax)
  end
  if self:GetOtherSubModule("FocusSubModule") then
    self.OnExposeMonsterHandle = self:GetOtherSubModule("FocusSubModule"):RegisterOnExposeNPC(self, self.OnExposeMonster)
  end
end

function s_BW_EOUI_ExposeObserveUI:OnUnInitialize()
  if self.ExposeModule then
    self.ExposeModule.MultiCastDelegate_OnObserveUIStateChange:UnRegister(self.OnObserveUIStateChangeHandle)
  end
  if self.ExposeSystem then
    self.ExposeSystem.Delegate_ObserveTextShow:UnBind()
    self.ExposeSystem.MultiCastDelegate_OnProgressReachMax:UnRegister(self.OnProgressReachMaxHandle)
  end
  if self:GetOtherSubModule("FocusSubModule") then
    self:GetOtherSubModule("FocusSubModule"):UnRegisterOnExposeNPC(self.OnExposeMonsterHandle)
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_BW_EOUI_ExposeObserveUI:OnActive()
end

function s_BW_EOUI_ExposeObserveUI:StartObserveUI()
  self.bInObserveState = true
  self.MainPanel_Lua:StartObserve()
  self.FocusBar_Lua:StartObserve()
  self.SwitchHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_Observe", _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason.SystemLogic)
end

function s_BW_EOUI_ExposeObserveUI:EndObserveUI()
  self.MainPanel_Lua:EndObserve()
  self.FocusBar_Lua:EndObserve()
  self.bInObserveState = false
  if self.SwitchHandle then
    self.SwitchHandle:OnSystemExit()
    self.SwitchHandle = nil
  end
end

function s_BW_EOUI_ExposeObserveUI:CloseObserveUI()
  self.MainPanel_Lua:Close()
end

function s_BW_EOUI_ExposeObserveUI:ObserveUITick(DeltaTime)
  self.OnCoreTickMultiDelegate:Broadcast(DeltaTime)
end

function s_BW_EOUI_ExposeObserveUI:OnObserveUIStateChange(bInObserveState)
  if bInObserveState then
    self:StartObserveUI()
  else
    self:EndObserveUI()
  end
end

function s_BW_EOUI_ExposeObserveUI:GetCurrentObserveInfo()
  return self.ExposeSystem:GetCurrentObserveInfo()
end

function s_BW_EOUI_ExposeObserveUI:GetMonsterObserveInfo(EnterBattleID)
  local MonsterObserveInfo = {}
  MonsterObserveInfo.NameDescID = -1
  MonsterObserveInfo.DangerDegree = 1
  MonsterObserveInfo.OrganizationDescID = -1
  MonsterObserveInfo.PersonalityList = {}
  MonsterObserveInfo.MonsterList = {}
  MonsterObserveInfo.DropItemList = {}
  MonsterObserveInfo.Tier = _SP.DataManager.DataEnumTypeConfig.MonsterTier.Normal
  if not EnterBattleID then
    return MonsterObserveInfo
  end
  local EnterBattleConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NPCEnterBattleConfigTable, EnterBattleID)
  if not EnterBattleConfig then
    _SP.Logger.LogWarn("s_BW_EOUI_ExposeObserveUI:GetMonsterObserveInfo()- can not get EnterBattleConfig in C_NPCEnterBattleConfigTable, EnterBattleID is %s", tostring(EnterBattleID))
    return MonsterObserveInfo
  end
  local ExposeInfoConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ExposeInfoTable, EnterBattleConfig.NPCMonsterShowInfoID)
  if not ExposeInfoConfig then
    _SP.Logger.LogWarn("s_BW_EOUI_ExposeObserveUI:GetMonsterObserveInfo() - can not get ExposeInfoConfig in C_ExposeInfoTable, EnterBattleID is %s", tostring(EnterBattleID))
    return MonsterObserveInfo
  end
  local PersonalityList = {}
  for index, PersonalityID in pairs(ExposeInfoConfig.Personality) do
    local PersonalityInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ExposeMonsterPersonalityTable, PersonalityID)
    if PersonalityInfo then
      PersonalityList[#PersonalityList + 1] = PersonalityInfo
    end
  end
  local DropItemList = {}
  if self.ExposeLimitSystem then
    local LeftCount, RewardItemMap = self.ExposeLimitSystem:GetCurExposeLimitInfo()
    if RewardItemMap then
      for itemID, itemNum in pairs(RewardItemMap) do
        DropItemList[#DropItemList + 1] = {ItemID = itemID, ItemNum = itemNum}
      end
    end
  end
  MonsterObserveInfo.DangerDegree = ExposeInfoConfig.DangerDegree
  MonsterObserveInfo.OrganizationDescID = ExposeInfoConfig.Organization
  MonsterObserveInfo.PersonalityList = PersonalityList
  MonsterObserveInfo.DropItemList = DropItemList
  local BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if not BattleMonsterSubModule then
    _SP.Logger.LogWarn("s_BW_EOUI_ExposeObserveUI:GetMonsterObserveInfo() - can not get BattleMonsterSubModule, EnterBattleID is %s", tostring(EnterBattleID))
    return MonsterObserveInfo
  end
  local MonsterInstanceIDList = ExposeInfoConfig.MonsterList
  local MonsterList = {}
  for _, MonsterInstanceID in pairs(MonsterInstanceIDList) do
    local MonsterInfo = {}
    local CurMonsterInfoConfig = BattleMonsterSubModule:GetMonsterInfoByInstanceID(MonsterInstanceID)
    MonsterInfo.Tier = BattleMonsterSubModule:GetMonsterTypeByInstanceID(MonsterInstanceID)
    MonsterInfo.ElementResistanceList = CurMonsterInfoConfig and CurMonsterInfoConfig.ElementResistance or {}
    MonsterInfo.HeadIconPath = CurMonsterInfoConfig and BattleMonsterSubModule:GetMonsterIconPathByIconID(CurMonsterInfoConfig.IconID)
    MonsterInfo.Level = BattleMonsterSubModule:GetBattleMonsterFinalLevel(MonsterInstanceID, nil, nil, EnterBattleID) or 1
    MonsterList[#MonsterList + 1] = MonsterInfo
  end
  MonsterObserveInfo.MonsterList = MonsterList
  local MonsterInfoConfig = BattleMonsterSubModule:GetMonsterInfoByInstanceID(EnterBattleConfig.BattleMonsterID)
  if not MonsterInfoConfig then
    _SP.Logger.LogWarn("s_BW_EOUI_ExposeObserveUI:GetMonsterObserveInfo() - can not get MonsterInfoConfig, BattleMonsterID is %s", tostring(EnterBattleConfig.BattleMonsterID))
    return MonsterObserveInfo
  end
  MonsterObserveInfo.Tier = BattleMonsterSubModule:GetMonsterTypeByInstanceID(EnterBattleConfig.BattleMonsterID)
  MonsterObserveInfo.NameDescID = MonsterInfoConfig.Name
  return MonsterObserveInfo
end

function s_BW_EOUI_ExposeObserveUI:GetSubRegionName(NPCSubRegionID)
  local SubRegionConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, NPCSubRegionID)
  if SubRegionConfig then
    return SubRegionConfig.NameID
  end
  return -1
end

function s_BW_EOUI_ExposeObserveUI:GetHumanObserveInfo(TitleID, DescID)
  local titleCfgTbl = _SP.DataManager.DBConfig.TableType.C_NPCCareerTable
  local descCfgTbl = _SP.DataManager.DBConfig.TableType.C_NPCDescTable
  if self.ExposeSystem:IsObservePlot() then
    titleCfgTbl = _SP.DataManager.DBConfig.TableType.C_PlotNameTable
    descCfgTbl = _SP.DataManager.DBConfig.TableType.C_PlotDescTable
  end
  local HumanObserveInfo = {}
  HumanObserveInfo.TitleTextID = -1
  HumanObserveInfo.DescTextID = -1
  local TitleConfig = _SP.DataManager:GetTableRowByID(titleCfgTbl, TitleID)
  if TitleConfig then
    HumanObserveInfo.TitleTextID = self.ExposeSystem:IsObservePlot() and TitleConfig.NameID or TitleConfig.CareerNameID
  else
    _SP.Logger.LogWarn("s_BW_EOUI_ExposeObserveUI:GetHumanObserveInfo() - can not get CareerConfig in C_NPCCareerTable, CareerID is %s", tostring(TitleID))
  end
  local DescConfig = _SP.DataManager:GetTableRowByID(descCfgTbl, DescID)
  if DescConfig then
    HumanObserveInfo.DescTextID = DescConfig.DescTextID
  else
    _SP.Logger.LogWarn("s_BW_EOUI_ExposeObserveUI:GetHumanObserveInfo() - can not get CareerConfig in C_NPCDescTable, DescID is %s", tostring(DescID))
  end
  return HumanObserveInfo
end

function s_BW_EOUI_ExposeObserveUI:ShowBarrageInfoList(BarrageInfoList, TurnID)
  _SP.Logger.LogFormat("s_BW_EOUI_ExposeObserveUI:ShowBarrageInfoList -  Total %s,TurnID %s,Total TurnID %d", tostring(#BarrageInfoList), tostring(TurnID), self.ExposeSystem:GetMaxTurnID())
  self.TurnID = TurnID
  local bLastTurn = TurnID == #self:GetCurrentObserveInfo().TurnList
  self.MainPanel_Lua:ShowBarrageInfoList(BarrageInfoList, bLastTurn)
  self.ParentSubModule.MultiCastDelegate_OnBarrageTurnStart:Broadcast()
end

function s_BW_EOUI_ExposeObserveUI:OnBarrageTurnEnd()
  if self.bInObserveState and self.ExposeSystem:GetMaxTurnID() ~= self.TurnID then
    self.ExposeSystem:SetTurnFinish(self.TurnID)
  end
end

function s_BW_EOUI_ExposeObserveUI:UpdateProgress(ChangeProgress)
  self.ExposeSystem:ProgressUpGrade(ChangeProgress)
end

function s_BW_EOUI_ExposeObserveUI:IsObserveMonster()
  _SP.Logger.LogFormat("s_BW_EOUI_ExposeObserveUI:IsObserveMonster -  IsObserveMonster %s ", tostring(self.ExposeSystem:IsObserveMonster()))
  return self.ExposeSystem:IsObserveMonster()
end

function s_BW_EOUI_ExposeObserveUI:GetMaxObserveProgress()
  return self.ExposeSystem.MaxObserveProgress
end

function s_BW_EOUI_ExposeObserveUI:IsProgressReachMax()
  return self.ExposeSystem:IsProgressReachMax()
end

function s_BW_EOUI_ExposeObserveUI:OnExposeMonster()
  self.MainPanel_Lua:OnExposeMonster()
  self.FocusBar_Lua:OnExposeMonster()
end

function s_BW_EOUI_ExposeObserveUI:OnProgressReachMax()
  self.MainPanel_Lua:OnProgressReachMax()
end

function s_BW_EOUI_ExposeObserveUI:TryExposeMonster()
  if self.bInObserveState then
    local FocusModule = self:GetOtherSubModule("FocusSubModule")
    if not FocusModule then
      return
    end
    local FocusInputSystem = FocusModule:GetSubModuleSystem("InputListener")
    if FocusInputSystem then
      FocusInputSystem:OnActionInFocusPress()
    end
  end
end

return s_BW_EOUI_ExposeObserveUI
