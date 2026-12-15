local lt_Common_HuntNodeDetail = {}

function lt_Common_HuntNodeDetail:OnConstruct(ParentSubModule, Widget)
  self.ParentSubModule = ParentSubModule
  self.WidgetBP = Widget
  self.HuntModule = ParentSubModule:GetOtherSubModule("MonsterHunt")
  if not self.HuntModule then
    _SP.Logger.LogWarn("lt_Common_HuntNodeDetail:OnConstruct self.HuntModule is nil")
    return
  end
  self.BattleMonsterSubModule = ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
  if not self.BattleMonsterSubModule then
    _SP.Logger.LogWarn("lt_Common_HuntNodeDetail:OnConstruct - self.BattleMonsterSubModule is nil")
    return
  end
  self.NodeType = {
    NormalSurvey = 1,
    BossSurvey = 2,
    BossNode = 3,
    FindNode = 4
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader("lt_Common_HuntNodeDetail")
  self.BindItemListClick = {}
end

function lt_Common_HuntNodeDetail:OnDestroy()
  self.ParentSubModule = nil
  self.NodeID = nil
  self.WidgetBP = nil
  self.NodeConfig = nil
  self.NodeType = nil
  self.CurNodeType = nil
  self.HuntModule = nil
  self.HuntObject = nil
  self.HuntConfig = nil
  self.BattleMonsterSubModule = nil
  self.DisabledEffectIDMap = nil
  self.DisabledFollowerIDMap = nil
  self:UnRegisterListDelegates()
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.OpenType = nil
end

function lt_Common_HuntNodeDetail:OpenNodeDetail(NodeID, OpenType)
  self.OpenType = OpenType or 1
  self.NodeID = NodeID
  if 1 == self.OpenType then
    local IsSuccess = self:OnloadData()
    if not IsSuccess then
      return
    end
  elseif 2 == self.OpenType then
    self.CurNodeType = self.NodeType.FindNode
  end
  self:ShowIntroduce()
  self:ShowSurveyText()
  self:ShowEffectDes()
  self:ShowBuffDes()
  self:ShowMonsterDes()
  self.WidgetBP.ScrollBox:ScrollToStart()
end

function lt_Common_HuntNodeDetail:OnloadData()
  self.NodeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, self.NodeID)
  if not self.NodeConfig then
    _SP.Logger.LogCfgError("C_HuntNodeUITable", self.NodeID, nil, "lt_Common_HuntNodeDetail:OnloadData - self.NodeConfig is nil")
    return false
  end
  self.CurNodeType = self:GetNodeType()
  self.HuntObject = self.HuntModule:GetCurrentHuntObject()
  if not self.HuntObject then
    _SP.Logger.LogWarn("lt_Common_HuntNodeDetail:OnConstruct - self.HuntObject is nil")
    return false
  end
  local HuntID = self.HuntObject:GetHuntID() or 0
  self.HuntConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntID)
  if not self.HuntConfig then
    _SP.Logger.LogCfgError("C_HuntUITable", HuntID, nil, "lt_Common_HuntNodeDetail:OnConstruct - self.HuntConfig is nil")
    return false
  end
  self.DisabledEffectIDMap, self.DisabledFollowerIDMap = self:GetDisabledEffectIDAndFollowerIDMap()
  return true
end

function lt_Common_HuntNodeDetail:ShowIntroduce()
  local IntroduceID
  if self.CurNodeType == self.NodeType.FindNode then
    local StageInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, self.NodeID)
    IntroduceID = StageInfo and StageInfo.DetailDescID or 0
  else
    IntroduceID = self.NodeConfig.DetailDescID or 0
  end
  local Introduce = self:GetLocalizedText(IntroduceID)
  self.WidgetBP.RichTxt_Introduction:SetText(Introduce)
end

function lt_Common_HuntNodeDetail:ShowSurveyText()
  self:SetVisibilitySafe(self.WidgetBP.Panel_Survey, UE.ESlateVisibility.Collapsed)
end

function lt_Common_HuntNodeDetail:ShowEffectDes()
  if self.CurNodeType ~= self.NodeType.BossSurvey then
    self:SetVisibilitySafe(self.WidgetBP.Panel_Effect, UE.ESlateVisibility.Collapsed)
  else
    self.EffectList = self:GetEffectList()
    if 0 == #self.EffectList then
      self:SetVisibilitySafe(self.WidgetBP.Panel_Effect, UE.ESlateVisibility.Collapsed)
      return
    end
    if self.WidgetBP.List_Effect and not self.EffectEntryInitializedHandle then
      self.EffectEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Effect.BP_OnEntryInitialized, self, self.OnEffectEntryInitialized)
    end
    self:SetVisibilitySafe(self.WidgetBP.Panel_Effect, UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Effect_Label.Text_Title:SetText(self:GetLocalizedText(1831100018))
    self.WidgetBP.List_Effect:BP_ResetItems(#self.EffectList)
  end
end

function lt_Common_HuntNodeDetail:ShowBuffDes()
  if self.CurNodeType ~= self.NodeType.BossNode then
    self:SetVisibilitySafe(self.WidgetBP.Panel_Buff, UE.ESlateVisibility.Collapsed)
    return
  end
  self.BuffList = self:GetBuffList()
  if 0 == #self.BuffList then
    self:SetVisibilitySafe(self.WidgetBP.Panel_Buff, UE.ESlateVisibility.Collapsed)
    return
  end
  if self.WidgetBP.List_Buff and not self.BuffEntryInitializedHandle then
    self.BuffEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Buff.BP_OnEntryInitialized, self, self.OnBuffEntryInitialized)
  end
  self:SetVisibilitySafe(self.WidgetBP.Panel_Buff, UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Buff_Label.Text_Title:SetText(self:GetLocalizedText(1831100016))
  self.WidgetBP.List_Buff:BP_ResetItems(#self.BuffList)
end

function lt_Common_HuntNodeDetail:ShowMonsterDes()
  self.BossList = {}
  self.MonsterIDList = {}
  if self.CurNodeType == self.NodeType.BossNode then
    self.BossList = self.HuntModule:GetBossListInternal(self.HuntConfig, self.DisabledFollowerIDMap)
    local BattleMonster = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
    if not self.BossList or 0 == #self.BossList or not BattleMonster then
      self:SetVisibilitySafe(self.WidgetBP.Panel_Boss, UE.ESlateVisibility.Collapsed)
      return
    end
    local BossMonsterInstanceID = self.HuntConfig.BosMonsterInstanceID or 0
    local MonsterInfo = BattleMonster:GetMonsterInfoByInstanceID(BossMonsterInstanceID)
    if MonsterInfo then
      table.insert(self.MonsterIDList, MonsterInfo.ID)
    end
    local FollowGroupID = self.HuntConfig.FollowGroupID or 0
    local FollowerGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntFollowerGroupTable) or {}
    for _, FollowerGroupInfo in pairs(FollowerGroupTable) do
      if FollowerGroupInfo.NodeFollowGroup == FollowGroupID then
        local FollowerID = FollowerGroupInfo.ID
        if not self.DisabledFollowerIDMap or not self.DisabledFollowerIDMap[FollowerID] then
          for _, PositionTagValue in pairs(FollowerGroupInfo.PositionTag or {}) do
            local MonsterInstanceID = self:GetMonsterInstanceIDFromFollowerPositionTag(PositionTagValue)
            if BattleMonster then
              local MonsterInfo = BattleMonster:GetMonsterInfoByInstanceID(MonsterInstanceID)
              if MonsterInfo then
                table.insert(self.MonsterIDList, MonsterInfo.ID)
              end
            end
          end
        end
      end
    end
  else
    local MonsterList = self.HuntModule:GetNodeMonsterInfoList(self.NodeID)
    if not MonsterList or 0 == #MonsterList then
      self:SetVisibilitySafe(self.WidgetBP.Panel_Boss, UE.ESlateVisibility.Collapsed)
      return
    end
    for i = 1, #MonsterList do
      local MonsterTempInfo = MonsterList[i]
      local MonsterTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MonsterInfoTable, MonsterTempInfo.MonsterInfo)
      if MonsterTableInfo then
        local MonsterInfo = self.HuntModule:BuildMonsterInfo(MonsterTableInfo, self:GetLocalizedText(MonsterTempInfo.ShowLevel), false)
        if MonsterInfo then
          table.insert(self.MonsterIDList, MonsterTableInfo.ID)
          self.BossList[#self.BossList + 1] = {
            ID = MonsterTableInfo.ID,
            Name = MonsterTableInfo.Name,
            IsBoss = MonsterInfo.IsBoss,
            IconPath = MonsterInfo.IconPath,
            Level = MonsterInfo.Level,
            ElementResistanceList = MonsterInfo.ElementResistanceList
          }
          _SP.Logger.Log("[lt_Common_HuntNodeDetail] ShowMonsterDes")
        end
      end
    end
  end
  if self.WidgetBP.List_Boss and not self.BossEntryInitializedHandle then
    self.BossEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Boss.BP_OnEntryInitialized, self, self.OnBossEntryInitialized)
  end
  self:SetVisibilitySafe(self.WidgetBP.Panel_Boss, UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Boss_Label.Text_Title:SetText(self:GetLocalizedText(1831100017))
  self.WidgetBP.List_Boss:BP_ResetItems(#self.BossList)
  self:ShowDeviceKey()
end

function lt_Common_HuntNodeDetail:ShowDeviceKey()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.WidgetBP.Boss_Label.InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Boss_Label.InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001009))
  else
    self.WidgetBP.Boss_Label.InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_Common_HuntNodeDetail:OnEffectEntryInitialized(DelegateID, ItemIndex, EntryWidget)
  local EffectInfo = self.EffectList[ItemIndex + 1]
  if not EffectInfo then
    _SP.Logger.LogWarn("lt_Common_HuntNodeDetail:OnEffectEntryInitialized - EffectInfo is nil")
    self:SetVisibilitySafe(EntryWidget, UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetVisibilitySafe(EntryWidget, UE.ESlateVisibility.SelfHitTestInvisible)
  local IsNodeCompleted = self:IsNodeDisplayCompleted(self.NodeID)
  self:SetVisibilitySafe(EntryWidget.Img_Grey, IsNodeCompleted and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  EntryWidget.RichTxt_describe:SetText(EffectInfo.DescribeText or "")
end

function lt_Common_HuntNodeDetail:OnBuffEntryInitialized(DelegateID, ItemIndex, EntryWidget)
  local BuffInfo = self.BuffList[ItemIndex + 1]
  if not BuffInfo then
    _SP.Logger.LogWarn("lt_Common_HuntNodeDetail:OnBuffEntryInitialized - BuffInfo is nil")
    self:SetVisibilitySafe(EntryWidget, UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetVisibilitySafe(EntryWidget, UE.ESlateVisibility.SelfHitTestInvisible)
  local IsNodeCompleted = self.DisabledEffectIDMap[BuffInfo.EffectID] or false
  self:SetVisibilitySafe(EntryWidget.Img_Grey, IsNodeCompleted and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if IsNodeCompleted then
    EntryWidget.WidgetSwitcher_Buff:SetActiveWidgetIndex(1)
    local IconPath = BuffInfo.IconPath
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadListIcon, ItemIndex, self.WidgetBP.List_Buff, "Img_BuffGray")
    EntryWidget.RichTxt_describeGray:SetText(BuffInfo.GrayText)
  else
    EntryWidget.WidgetSwitcher_Buff:SetActiveWidgetIndex(0)
    local IconPath = BuffInfo.IconPath
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadListIcon, ItemIndex, self.WidgetBP.List_Buff, "Img_Buff")
    EntryWidget.RichTxt_describe:SetText(BuffInfo.Text)
  end
end

function lt_Common_HuntNodeDetail:OnBossEntryInitialized(DelegateID, ItemIndex, EntryWidget)
  local IndexN = ItemIndex + 1
  local BossInfo = self.BossList[IndexN]
  if not BossInfo then
    _SP.Logger.LogWarn("lt_Common_HuntNodeDetail:OnBossEntryInitialized - BossInfo is nil")
    self:SetVisibilitySafe(EntryWidget, UE.ESlateVisibility.Collapsed)
    return
  end
  self:SetVisibilitySafe(EntryWidget, UE.ESlateVisibility.SelfHitTestInvisible)
  local IconPath = BossInfo.IconPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadListIcon, ItemIndex, self.WidgetBP.List_Boss, "ImgAvatar")
  self:SetVisibilitySafe(EntryWidget.TextLevel, UE.ESlateVisibility.Collapsed)
  EntryWidget.TextLevelNum:SetText(BossInfo.Level)
  local TempVarInt = BossInfo.ElementResistanceList[1]
  if TempVarInt then
    local CharacterElementInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, TempVarInt)
    if CharacterElementInfo and CharacterElementInfo.ElementIconColor then
      self:SetVisibilitySafe(EntryWidget.ImgProperty, UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(CharacterElementInfo.ElementIconColor, self, self.OnLoadListIcon, ItemIndex, self.WidgetBP.List_Boss, "ImgProperty")
    else
      self:SetVisibilitySafe(EntryWidget.ImgProperty, UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetVisibilitySafe(EntryWidget.ImgProperty, UE.ESlateVisibility.Collapsed)
  end
  self.BindItemListClick[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Btn_Click.OnClicked, self, self.OnClickItem, IndexN)
end

function lt_Common_HuntNodeDetail:OnClickItem(delegateID, Index)
  local ActiveParams = {
    LevelDetailTitleTranID = 1910000330,
    LevelDetailDescList = {},
    MonsterIDList = self.MonsterIDList,
    MonsterLevelList = nil,
    WPEntryID = nil,
    FixPageIndex = 1,
    TileTransID = 1831100017
  }
  _SP.SystemFunctionController:SwitchMutexGroup("LevelDetailInfo", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "LevelDetailInfo", ActiveParams, false)
end

function lt_Common_HuntNodeDetail:UnRegisterListDelegates()
  if self.EffectEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EffectEntryInitializedHandle)
    self.EffectEntryInitializedHandle = nil
  end
  if self.BuffEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BuffEntryInitializedHandle)
    self.BuffEntryInitializedHandle = nil
  end
  if self.BossEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BossEntryInitializedHandle)
    self.BossEntryInitializedHandle = nil
  end
  for _, v in pairs(self.BindItemListClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
end

function lt_Common_HuntNodeDetail:OnLoadListIcon(Texture, Index, WidgetList, ChildName)
  if not Texture or not WidgetList then
    return
  end
  local Widget = WidgetList:GetEntryWidgetFromItem(Index)
  if Widget and Widget[ChildName] then
    Widget[ChildName]:SetBrushFromTexture(Texture)
  end
end

function lt_Common_HuntNodeDetail:GetNodeType()
  if 1 == self.NodeConfig.Type then
    return self.NodeType.NormalSurvey
  elseif 2 == self.NodeConfig.Type then
    return self.NodeType.BossSurvey
  elseif 3 == self.NodeConfig.Type then
    return self.NodeType.BossNode
  end
  return self.NodeType.NormalSurvey
end

function lt_Common_HuntNodeDetail:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return "\230\151\160\233\133\141\231\189\174"
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or "\233\133\141\231\189\174\233\148\153\232\175\175"
end

function lt_Common_HuntNodeDetail:IsNodeDisplayCompleted(NodeID)
  if not (self.HuntObject and NodeID) or 0 == NodeID then
    return false
  end
  return self.HuntObject:IsNodeCompleted(NodeID) or self.HuntObject:IsNodeAbandoned(NodeID)
end

function lt_Common_HuntNodeDetail:SetVisibilitySafe(Widget, Vis)
  if Widget and Widget:GetVisibility() ~= Vis then
    Widget:SetVisibility(Vis)
  end
end

function lt_Common_HuntNodeDetail:GetBuffList()
  local BuffList = {}
  if self.HuntConfig then
    local EffectGroupID = self.HuntConfig.EffectGroupID or 0
    local EffectConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HuntEffectGroupTable) or {}
    for _, EffectConfig in pairs(EffectConfigTable) do
      if EffectConfig.EffectGroupID == EffectGroupID then
        table.insert(BuffList, {
          Text = self:GetLocalizedText(EffectConfig.EffectDescID),
          GrayText = self:GetLocalizedText(EffectConfig.RemoveEffectDescID),
          IconPath = EffectConfig.EffectIcon or "",
          EffectID = EffectConfig.ID
        })
      end
    end
  end
  table.sort(BuffList, function(A, B)
    return (A.Text or "") < (B.Text or "")
  end)
  return BuffList
end

function lt_Common_HuntNodeDetail:GetEffectList()
  local EffectList = {}
  if self.NodeConfig then
    local EffectDescID = self.NodeConfig.EffectDescID or 0
    if EffectDescID > 0 then
      EffectList[#EffectList + 1] = {
        DescribeText = self:GetLocalizedText(EffectDescID),
        IconPath = nil
      }
    end
  end
  return EffectList
end

function lt_Common_HuntNodeDetail:GetMonsterInstanceIDFromFollowerPositionTag(PositionTagValue)
  if nil == PositionTagValue or "" == PositionTagValue then
    return 0
  end
  local PositionTagPartList = _SP.SPUtil.split(tostring(PositionTagValue), "=")
  if PositionTagPartList and #PositionTagPartList > 0 then
    local MonsterInstanceID = tonumber(PositionTagPartList[1]) or 0
    return MonsterInstanceID
  end
  return 0
end

function lt_Common_HuntNodeDetail:GetDisabledEffectIDAndFollowerIDMap()
  local DisabledEffectIDMap = {}
  local DisabledFollowerIDMap = {}
  for NodeID, _ in pairs(self.HuntObject:GetAllNodes() or {}) do
    local bNodeCompleted = self:IsNodeDisplayCompleted(NodeID)
    if bNodeCompleted then
      local ClueConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
      local DisableEffectID = ClueConfig and ClueConfig.DisableEffectID or 0
      if DisableEffectID and 0 ~= DisableEffectID then
        DisabledEffectIDMap[DisableEffectID] = true
      end
      local DisableFollowID = ClueConfig and ClueConfig.DisableFollow or 0
      if DisableFollowID and 0 ~= DisableFollowID then
        DisabledFollowerIDMap[DisableFollowID] = true
      end
    end
  end
  return DisabledEffectIDMap, DisabledFollowerIDMap
end

return lt_Common_HuntNodeDetail
