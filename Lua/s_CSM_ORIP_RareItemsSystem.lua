local s_CSM_ORIP_RareItemsSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_ORIP_RareItemsSystem:OnConstruct()
  _SP.Logger.Log("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnConstruct ")
  self.OnStartShowRareItemsDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEndShowRareItemsDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitingListHandle = nil
  self.WaitingListKey = "ObtainRareItemsPopup"
  self.DisplayIndex = 0
  self.DisplayItemLength = 0
  self.OriginalRareItemList = {}
  self.OriginalRareItemLength = 0
  self.DisplayRareItemList = {}
  self.RareItemSource = 0
  self.SequencePlayer = nil
  self.SequenceCharactersID = {}
  self.bPreloadSequences = false
  self._SpecialTopSkipUISwitcherHandle = nil
  self.bPendingConsumeFinished = false
end

function s_CSM_ORIP_RareItemsSystem:OnInitialize()
  _SP.Logger.Log("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnInitialize ")
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ObtainRareItems
  })
  self.SequencePlayer = self.ParentSubModule:GetSequencePlayer()
  if not self.SequencePlayer then
    _SP.Logger.LogError("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnInitialize: SequencePlayer is nil")
  end
end

function s_CSM_ORIP_RareItemsSystem:OnUnInitialize()
  _SP.Logger.Log("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnUnInitialize ")
  self.bPendingConsumeFinished = false
  if self.OnStartShowRareItemsDelegate then
    self.OnStartShowRareItemsDelegate:RemoveAll()
    self.OnStartShowRareItemsDelegate = nil
  end
  if self.OnEndShowRareItemsDelegate then
    self.OnEndShowRareItemsDelegate:RemoveAll()
    self.OnEndShowRareItemsDelegate = nil
  end
  self:_ExitSpecialTopSkipUI()
end

function s_CSM_ORIP_RareItemsSystem:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnSystemFunctionLoad")
  if Params and Params.LoadParams and Params.LoadParams.RareItemsPopup and not self.bPreloadSequences then
    self:StartPreloadSequences(Params.LoadParams.RareItemsPopup.RareItemList)
  end
  if WaitingList and self.SequencePlayer then
    self.SequencePlayer:LoadAllSequenceInWaitingList(WaitingList)
  end
end

function s_CSM_ORIP_RareItemsSystem:OnSystemFunctionActive(Params)
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnSystemFunctionActive")
  if Params.ActiveParams and Params.ActiveParams.RareItemsPopup then
    self.OriginalRareItemList = Params.ActiveParams.RareItemsPopup.RareItemList
    self.RareItemSource = Params.ActiveParams.RareItemsPopup.RareItemSource
    self.OriginalRareItemLength = _SP.SPUtil.CountTableNum(self.OriginalRareItemList)
    self:_OnStartShowRareItems()
  else
    _SP.Logger.LogError("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnSystemFunctionActive: ActiveParams is nil or ActiveParams.RareItemList is nil")
  end
end

function s_CSM_ORIP_RareItemsSystem:OnSystemFunctionDeActive(Params)
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnSystemFunctionDeActive")
  self.bPendingConsumeFinished = true
  self:_ClearData()
  if self.SequencePlayer then
    self.SequencePlayer:ResetSequencePlayer()
  end
  self.ViewModel:CloseWidget("UMG_ObtainRareItem_Popup_New")
  self:_ExitSpecialTopSkipUI()
end

function s_CSM_ORIP_RareItemsSystem:OnSystemFunctionSwitchFinish(SwitcherHandle, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  if not self.bPendingConsumeFinished or "ObtainRareItemsPopup" ~= SystemFunctionGroup_From or "ObtainRareItemsPopup" ~= SystemFunctionGroup_Belong or "ObtainRareItemsPopup" == SystemFunctionGroup_To then
    return
  end
  self.bPendingConsumeFinished = false
  self.ParentSubModule:NotifyConsumeFinished()
end

function s_CSM_ORIP_RareItemsSystem:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_ORIP_RareItemsSystem:ShowSpecialTopSkipUI()
  local SkipModule = self.ParentSubModule:GetOtherSubModule("SpecialTopSkipUI")
  if SkipModule then
    SkipModule:ShowSkipUI()
    SkipModule:OverrideSkipCallback(self, self._OnSpecialTopSkipCallback)
  elseif not self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle = _SP.SystemFunctionController:SwitchFloatingGroup("SpecialTopSkipUI", "SpecialTopSkipUI", {
      LuaObject = self,
      CallBack = self._OnSpecialTopSkipCallback
    })
  end
end

function s_CSM_ORIP_RareItemsSystem:HideSpecialTopSkipUI()
  local SkipModule = self.ParentSubModule:GetOtherSubModule("SpecialTopSkipUI")
  if SkipModule then
    SkipModule:HideSkipUI()
  end
end

function s_CSM_ORIP_RareItemsSystem:_ExitSpecialTopSkipUI()
  if self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle:OnSystemExit()
    self._SpecialTopSkipUISwitcherHandle = nil
  end
end

function s_CSM_ORIP_RareItemsSystem:_OnSpecialTopSkipCallback()
  local Controller = self.ViewModel:GetWidgetLuaObject("UMG_ObtainRareItem_Popup_New")
  if Controller then
    Controller:SkipLogic()
  end
end

function s_CSM_ORIP_RareItemsSystem:_ClearData()
  self.DisplayIndex = 0
  self.DisplayItemLength = 0
  self.DisplayRareItemList = {}
  self.OriginalRareItemList = {}
  self.OriginalRareItemLength = 0
  self.RareItemSource = 0
  self.bPreloadSequences = false
  self.SequenceCharactersID = {}
end

function s_CSM_ORIP_RareItemsSystem:_OnStartShowRareItems()
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:_OnStartShowRareItems: GachaResultSource:%d", self.RareItemSource)
  if not self.OriginalRareItemList or _SP.SPUtil.CountTableNum(self.OriginalRareItemList) <= 0 then
    _SP.Logger.LogError("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:_OnStartShowRareItems: RareItemList is nil or empty")
    self:_StopShowRareItems()
    return
  end
  self.DisplayIndex = 0
  self.DisplayItemLength = self.OriginalRareItemLength
  self.DisplayRareItemList = _SP.DeepCopyTable(self.OriginalRareItemList, {})
  self:_OnDisplayNextRareItem()
end

function s_CSM_ORIP_RareItemsSystem:_StopShowRareItems()
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:_StopShowRareItems: GachaResultSource:%d", self.RareItemSource)
  self:HideSpecialTopSkipUI()
  self.OnEndShowRareItemsDelegate:Broadcast(self.RareItemSource)
  self:TryExitSystem()
end

function s_CSM_ORIP_RareItemsSystem:_OnDisplayNextRareItem()
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:_DisplayNextRareItem: DisplayIndex:%d", self.DisplayIndex)
  if self.DisplayIndex >= self.DisplayItemLength then
    self:_StopShowRareItems()
    return
  end
  self.DisplayIndex = self.DisplayIndex + 1
  local PreciousAwardData = self.DisplayRareItemList[self.DisplayIndex]
  if not PreciousAwardData then
    _SP.Logger.LogError("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:_DisplayNextRareItem: Cant find PreciousAwardData! DisplayIndex:%d", self.DisplayIndex)
    self:_StopShowRareItems()
    return
  end
  self.PreciousAwardData = PreciousAwardData
  self.ViewModel:OpenWidget("UMG_ObtainRareItem_Popup_New")
end

function s_CSM_ORIP_RareItemsSystem:RegisterOnStartShowRareItemsDelegate(LuaObject, Callback, ...)
  return self.OnStartShowRareItemsDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ORIP_RareItemsSystem:UnRegisterOnStartShowRareItemsDelegate(BindID)
  self.OnStartShowRareItemsDelegate:UnRegister(BindID)
end

function s_CSM_ORIP_RareItemsSystem:RegisterOnEndShowRareItemsDelegate(LuaObject, Callback, ...)
  return self.OnEndShowRareItemsDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_ORIP_RareItemsSystem:UnRegisterOnEndShowRareItemsDelegate(BindID)
  self.OnEndShowRareItemsDelegate:UnRegister(BindID)
end

function s_CSM_ORIP_RareItemsSystem:StartPreloadSequences(RareItemList)
  if not RareItemList then
    _SP.Logger.LogError("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:LoadRareItemSequence: RareItemData is nil")
    return
  end
  if self.bPreloadSequences then
    return
  end
  self.SequenceCharactersID = {}
  for _, RareItemData in pairs(RareItemList) do
    local CharacterID = RareItemData.CharacterID
    if CharacterID and CharacterID > 0 then
      local CharacterClientConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, CharacterID)
      if CharacterClientConfig then
        local AcquireSequenceID = CharacterClientConfig.AcquireSequenceID
        if AcquireSequenceID and AcquireSequenceID > 0 then
          self.SequenceCharactersID[#self.SequenceCharactersID + 1] = CharacterID
        end
      else
        _SP.Logger.LogCfgError("C_CharacterClientTable", CharacterID, nil, "[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:StartPreloadSequences: cant find character config in C_CharacterClientTable CharacterID:%d", CharacterID)
      end
    end
  end
  if self.SequencePlayer and #self.SequenceCharactersID > 0 then
    self.bPreloadSequences = true
    self.SequencePlayer:AllowPlay(false)
    self.SequencePlayer:PreloadSequenceForCharacters(self.SequenceCharactersID)
  end
end

function s_CSM_ORIP_RareItemsSystem:GetDisplayIndex()
  return self.DisplayIndex
end

function s_CSM_ORIP_RareItemsSystem:GetRareItemLength()
  return self.DisplayItemLength
end

function s_CSM_ORIP_RareItemsSystem:OnSkipCurrentRareItem()
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnSkipCurrentRareItem: DisplayIndex:%d, DisplayItemLength:%d", self.DisplayIndex, self.DisplayItemLength)
  if self.SequencePlayer then
    self.SequencePlayer:TryStopSequence()
  end
  if self.DisplayIndex >= self.DisplayItemLength then
    self:_StopShowRareItems()
    return
  end
  local LastDisplayIndex = self.DisplayIndex
  local LastDisplayRareItemList = _SP.DeepCopyTable(self.DisplayRareItemList, {})
  local LastDisplayItemLength = self.DisplayItemLength
  self.DisplayRareItemList = {}
  self.DisplayItemLength = 0
  self.DisplayIndex = 0
  if LastDisplayIndex < LastDisplayItemLength then
    for i = LastDisplayIndex + 1, LastDisplayItemLength do
      local PreciousAwardData = LastDisplayRareItemList[i]
      local bKeepDisplay = PreciousAwardData and PreciousAwardData.Rare >= _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold
      if PreciousAwardData and not bKeepDisplay and PreciousAwardData.IsNew == true then
        bKeepDisplay = self.ParentSubModule:GetObtainRareItemPerformPolicy(PreciousAwardData)
      end
      if bKeepDisplay then
        self.DisplayRareItemList[#self.DisplayRareItemList + 1] = PreciousAwardData
        self.DisplayItemLength = self.DisplayItemLength + 1
      end
    end
  end
  if self.DisplayItemLength <= 0 then
    _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnSkipCurrentRareItem: reset rareItemList is empty")
    self:_StopShowRareItems()
  else
    self:_OnDisplayNextRareItem()
  end
end

function s_CSM_ORIP_RareItemsSystem:OnDisplayRareItemComplete()
  _SP.Logger.LogFormat("[ObtainRareItems] s_CSM_ORIP_RareItemsSystem:OnDisplayRareItemComplete: DisplayIndex:%d, DisplayItemLength:%d", self.DisplayIndex, self.DisplayItemLength)
  if self.DisplayIndex >= self.DisplayItemLength then
    self:_StopShowRareItems()
  else
    self:_OnDisplayNextRareItem()
  end
end

function s_CSM_ORIP_RareItemsSystem:AllowPlay(allow_play)
  if self.SequencePlayer then
    self.SequencePlayer:AllowPlay(allow_play)
  end
end

function s_CSM_ORIP_RareItemsSystem:PlaySequence(character_id)
  if self.SequencePlayer then
    self.SequencePlayer:PlaySequence(character_id)
  end
end

function s_CSM_ORIP_RareItemsSystem:ResetSequencePlayer()
  if self.SequencePlayer then
    self.SequencePlayer:Reset()
  end
end

function s_CSM_ORIP_RareItemsSystem:GetSequenceCharactersID()
  return _SP.DeepCopyTable(self.SequenceCharactersID, {})
end

function s_CSM_ORIP_RareItemsSystem:GetDisplayItemLength()
  return self.DisplayItemLength
end

function s_CSM_ORIP_RareItemsSystem:GetPreciousAwardData()
  return _SP.DeepCopyTable(self.PreciousAwardData, {})
end

return s_CSM_ORIP_RareItemsSystem
