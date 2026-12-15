local c_UMG_Hunt_Progress_Feedback = _SP.MakeClass("Module/CommonSubModule/SubModule_MiddleUpPop/Controller/c_MiddlePopup_UIBase")
local ProgressTime = 0.2

function c_UMG_Hunt_Progress_Feedback:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tilte_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_Particle_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_1_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Glow_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Particle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not self.MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback OnInitialize() MonsterHuntModule is nil")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
end

function c_UMG_Hunt_Progress_Feedback:OnUnInitialize()
  self.MonsterHuntModule = nil
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.PlayAnimationWidget = nil
  self.AnimationName = nil
  self.ActiveWidgetIndex = nil
  if self.TweenTool and self.TweenToolRegisterID then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
    self.TweenToolRegisterID = nil
  end
  self.PercentData = nil
  self.CurStageIndex = nil
  self.MaxStageIndex = nil
  self.StartPercent = nil
  self.EndPercent = nil
end

function c_UMG_Hunt_Progress_Feedback:OnShow()
  self.BindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CallActiveAnimation, self, self.ActiveAnimation)
  self:StopAllUserWidgetAnimationEvent()
  local PlaySpeed = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_HuntConstConfigTable, "MiddleUpAnimationScale") or 1000
  self:PlayAnimation("Anim_In", 0, 1, 0, PlaySpeed / 1000)
  self.CurrentAnimationName = "Anim_In"
  self.AnimationPlaying = true
end

function c_UMG_Hunt_Progress_Feedback:ActiveAnimation()
  _SP.Logger.Log("c_UMG_Hunt_Progress_Feedback ActiveAnimation start = %s, end = %s", self.StartPercent, self.EndPercent)
  local PlaySpeed = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_HuntConstConfigTable, "MiddleUpAnimationScale") or 1000
  local Time = ProgressTime / (PlaySpeed / 1000)
  if self.TweenTool and self.TweenToolRegisterID and self.EndPercent and self.StartPercent then
    if self.StartPercent >= self.EndPercent then
      if self.ActiveWidgetIndex and self.PlayAnimationWidget then
        self:SetWidgetLuaBindingValue("Slider_Glow_Visibility", UE.ESlateVisibility.Collapsed)
        self.PlayAnimationWidget.Sw_State:SetActiveWidgetIndex(self.ActiveWidgetIndex)
      end
      return
    end
    self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, self.StartPercent, self.EndPercent, Time, 0, self.UpdateMatProgress)
    self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, self.StartPercent, self.EndPercent, Time, 0, self.UpdateSilderProgress, self.OnValueChangeFinished)
  end
end

function c_UMG_Hunt_Progress_Feedback:OnValueChangeFinished()
  if self.PlayAnimationWidget and self.AnimationName and self.PlayAnimationWidget[self.AnimationName] then
    self.PlayAnimationWidget:PlayAnimation(self.PlayAnimationWidget[self.AnimationName])
    if self.ActiveWidgetIndex then
      self:SetWidgetLuaBindingValue("Slider_Glow_Visibility", UE.ESlateVisibility.Collapsed)
      self.PlayAnimationWidget.Sw_State:SetActiveWidgetIndex(self.ActiveWidgetIndex)
    end
    if self.CurStageIndex == self.MaxStageIndex then
      self:UpdateMatProgress(1)
    end
  end
end

function c_UMG_Hunt_Progress_Feedback:OnHidden()
  if self.BindID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindID)
    self.BindID = nil
  end
  local b_show_popup = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_HuntConstConfigTable, "BHuntProgressPopup") or 0
  if 1 == b_show_popup then
    self:OnOpenHuntDetailTimer()
  end
end

function c_UMG_Hunt_Progress_Feedback:InitData(showData)
  if not showData then
    _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback UpdateContext() showData is nil")
    return
  end
  local HuntID = showData[1]
  local NodeID = showData[2]
  local HuntTarget = self.MonsterHuntModule and self.MonsterHuntModule:GetHuntObject(HuntID)
  if not HuntTarget then
    _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback OnShow() HuntTarget is nil")
    return
  end
  local CHuntData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntUITable, HuntID)
  if not CHuntData then
    _SP.Logger.LogCfgError("C_HuntUITable", HuntID, nil, "c_UMG_Hunt_Progress_Feedback - CHuntData is nil, HuntID=%s", tostring(HuntID))
    return
  end
  local NodeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntNodeUITable, NodeID)
  if not NodeConfig then
    _SP.Logger.LogCfgError("C_HuntNodeUITable", NodeID, nil, "c_UMG_Hunt_Progress_Feedback - NodeConfig is nil, NodeID=%s", tostring(NodeID))
    return
  end
  local current_index, count, completed_percent, stage_id = HuntTarget:GetStageProgress()
  self.MaxStageIndex = count
  local NodeStageID = self:GetStageIDByNodeID(NodeID)
  self.IsHadCompeltedStageNode = showData[3] or stage_id ~= NodeStageID
  self.CurNodeStagePercent = self.IsHadCompeltedStageNode and 1 or math.min(completed_percent / 100, 1)
  local targetPrecent = self:GetTargetPrecent(stage_id)
  local IsStageCompleted = completed_percent >= targetPrecent
  local HadCompletedIndex = IsStageCompleted and current_index or current_index - 1
  local CurStageID = stage_id
  if 0 == completed_percent then
    local CurCompletedStageID = self.MonsterHuntModule:GetCurrentStageIDByIndex(current_index - 1) or stage_id
    local StageConfig = self.MonsterHuntModule:GetPStageConfigByID(CurCompletedStageID)
    local IsAutoUnlock = false
    if StageConfig then
      IsAutoUnlock = 1 == StageConfig.AutoUnlock
    end
    if IsAutoUnlock then
      IsStageCompleted = true
      CurStageID = CurCompletedStageID
      HadCompletedIndex = current_index - 1
    end
  end
  local textId = 1831100011
  local StageConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, CurStageID)
  local Name = StageConfig and StageConfig.CardNameID or 0
  if not IsStageCompleted then
    textId = 1831100010
    Name = NodeConfig.CardNameID
  elseif HadCompletedIndex == count then
    textId = 1831100027
    Name = NodeConfig.CardNameID
  end
  self:SetWidgetLuaBindingValue("Text_Tilte_Text", self:GetLocalizedText(textId))
  self:SetWidgetLuaBindingValue("Text_Description_Text", self:GetLocalizedText(Name))
  local IconPath = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_BigWorld/BW_HuntBillboardUI/T_HuntBillboard_Icon_Roi.T_HuntBillboard_Icon_Roi"
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP, "Img_Exploration")
  local MaxCount = 4
  for i = 1, MaxCount do
    local WidgetName = "UMG_Regional_Progress_Item"
    if i > 1 then
      WidgetName = "UMG_Regional_Progress_Item_" .. tostring(i - 1)
    end
    local ItemWidget = self.WidgetBP[WidgetName]
    if not ItemWidget then
      _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback OnShow() ItemWidget is nil")
      return
    end
    if count < i then
      ItemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      ItemWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if HadCompletedIndex >= i then
        if HadCompletedIndex == i then
          self.PlayAnimationWidget = ItemWidget
          self.AnimationName = i == count and "ActivateAnim" or "UnlockAnim"
          self.ActiveWidgetIndex = i == count and 1 or 2
          ItemWidget.Sw_State:SetActiveWidgetIndex(i == count and 4 or 0)
        else
          ItemWidget.Sw_State:SetActiveWidgetIndex(i == count and 1 or 2)
        end
      else
        ItemWidget.Sw_State:SetActiveWidgetIndex(i == count and 4 or 0)
      end
      ItemWidget.Text_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.PercentData = self:GetCommonPercentData(count)
  self.CurStageIndex = HadCompletedIndex
  local LastNodePercent = self:GetStagePercentByID(NodeStageID, NodeID) / 100
  self.LastNodeStagePercent = math.min(1, LastNodePercent)
  self:SetBarProcess(HadCompletedIndex)
end

function c_UMG_Hunt_Progress_Feedback:SetBarProcess(StageIndex)
  _SP.Logger.Log("c_UMG_Hunt_Progress_Feedback SetBarProcess LastNodeStagePercent=%s, CurNodeStagePercent=%s", self.LastNodeStagePercent, self.CurNodeStagePercent)
  local VisibilityValue = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingValue("Slider_Particle_Visibility", VisibilityValue)
  self:SetWidgetLuaBindingValue("Slider_Glow_1_Visibility", VisibilityValue)
  self:SetWidgetLuaBindingValue("Slider_Glow_Visibility", VisibilityValue)
  local LastPercent = self.PercentData and self.PercentData[StageIndex - 1] or 0
  local TargetPercent = self.PercentData and self.PercentData[StageIndex] or 0
  self.StartPercent = LastPercent + (TargetPercent - LastPercent) * self.LastNodeStagePercent
  self.EndPercent = LastPercent + (TargetPercent - LastPercent) * self.CurNodeStagePercent
  self:UpdateSilderProgress(self.StartPercent)
  self:UpdateMatProgress(self.StartPercent)
end

function c_UMG_Hunt_Progress_Feedback:UpdateSilderProgress(Percent)
  self:SetWidgetLuaBindingValue("Slider_Particle_Value", 1 - Percent)
  self:SetWidgetLuaBindingValue("Slider_Glow_1_Value", Percent)
  self:SetWidgetLuaBindingValue("Slider_Glow_Value", Percent)
end

function c_UMG_Hunt_Progress_Feedback:UpdateMatProgress(Percent)
  local DynMat = self.WidgetBP.Img_Progress_Line:GetDynamicMaterial()
  if not DynMat then
    _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback UpdateMatProgress() DynMat is nil")
    return
  end
  DynMat:SetScalarParameterValue("Percent", Percent)
end

function c_UMG_Hunt_Progress_Feedback:Anim_In_OnAnimationEnd()
  self:PlayAnimation_ReceiveEndByTimer("Anim_Out")
  self.CurrentAnimationName = "Anim_Out"
end

function c_UMG_Hunt_Progress_Feedback:Anim_Out_OnAnimationEnd()
  self.ParentSubModule:RemoveCurPopUp()
  self.AnimationPlaying = false
  self.CurrentAnimationName = false
end

function c_UMG_Hunt_Progress_Feedback:GetTargetPrecent(stage_id)
  local stage_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntStageTable, stage_id)
  if not stage_cfg then
    _SP.Logger.LogCfgError("P_HuntStageTable", stage_id, nil, "[HuntTarget] IsStageCompleted - \232\142\183\229\143\150\233\152\182\230\174\181\233\133\141\231\189\174\229\164\177\232\180\165, stage_id=%s", tostring(stage_id))
    return 100
  end
  return stage_cfg.Percent
end

function c_UMG_Hunt_Progress_Feedback:OnLoadIcon(Texture, Widget, ChildName)
  if not Texture then
    _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback OnLoadIcon() Texture is nil")
    return
  end
  if Widget and Widget[ChildName] then
    Widget[ChildName]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Hunt_Progress_Feedback:GetCommonPercentData(Count)
  if not Count or Count <= 0 then
    _SP.Logger.LogWarn("c_UMG_Hunt_Progress_Feedback GetCommonPercentData() Count is nil")
    return 0
  end
  local MaxWidth = self.WidgetBP.MaxWidth
  local ChildWidth = self.WidgetBP.ItemWidth
  local Padding = self.WidgetBP.ItemPadding
  local TotalChildWidth = ChildWidth + 2 * Padding
  local Padding = math.max((MaxWidth - TotalChildWidth * Count) * 0.5, 0)
  local PercentData = {}
  local CurWidth = 0
  for i = 1, Count do
    if 1 == i then
      CurWidth = CurWidth + Padding + TotalChildWidth * 0.5
    else
      CurWidth = CurWidth + TotalChildWidth
    end
    PercentData[i] = CurWidth / MaxWidth
  end
  return PercentData
end

function c_UMG_Hunt_Progress_Feedback:GetLocalizedText(TextID)
  if nil == TextID or 0 == TextID or "" == TextID then
    return "\230\156\170\233\133\141\231\189\174"
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or "\230\156\170\233\133\141\231\189\174"
end

function c_UMG_Hunt_Progress_Feedback:OnOpenHuntDetailTimer()
  local MonsterHuntModule = self:GetOtherSubModule("MonsterHunt")
  if not MonsterHuntModule then
    _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup: MonsterHuntModule is nil")
    return
  end
  local HuntSource = MonsterHuntModule.OpenDetectiveHandbookSource
  MonsterHuntModule:OpenDetectiveHandbook(HuntSource.ProgressAdvance)
end

function c_UMG_Hunt_Progress_Feedback:GetStageIDByNodeID(CurNodeID)
  if not self.MonsterHuntModule then
    _SP.Logger.LogWarn("[c_UMG_Hunt_Progress_Feedback] GetStageIDByNodeID - \232\142\183\229\143\150 MonsterHuntModule \229\164\177\232\180\165")
    return 0
  end
  local HuntObject = self.MonsterHuntModule:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[c_UMG_Hunt_Progress_Feedback] GetStageIDByNodeID - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return 0
  end
  local HuntID = HuntObject:GetHuntID() or 0
  local PStageConfigList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntStageTable)
  if not PStageConfigList then
    _SP.Logger.LogCfgError("P_HuntStageTable", nil, nil, "[c_UMG_Hunt_Progress_Feedback] GetStageIDByNodeID - \232\142\183\229\143\150 PStageConfigList \229\164\177\232\180\165")
    return 0
  end
  for _, PStageConfig in pairs(PStageConfigList) do
    if PStageConfig.NodeIDList and HuntID == PStageConfig.HuntID then
      for _, NodeID in pairs(PStageConfig.NodeIDList) do
        if CurNodeID == NodeID then
          return PStageConfig.ID
        end
      end
    end
  end
  return 0
end

function c_UMG_Hunt_Progress_Feedback:GetStagePercentByID(StageID, DisableNodeID)
  local HuntObject = self.MonsterHuntModule:GetCurrentHuntObject()
  if not HuntObject then
    _SP.Logger.LogWarn("[c_UMG_Hunt_Progress_Feedback] GetStageIDByNodeID - \232\142\183\229\143\150 HuntObject \229\164\177\232\180\165")
    return 0
  end
  local StageConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HuntStageTable, StageID)
  if not StageConfig then
    _SP.Logger.LogWarn("[c_UMG_Hunt_Progress_Feedback] GetStagePercentByID - \232\142\183\229\143\150 StageConfig \229\164\177\232\180\165")
    return 0
  end
  local CurPercent = 0
  for _, NodeID in pairs(StageConfig.NodeIDList or {}) do
    local IsCompleted = HuntObject:IsNodeCompleted(NodeID)
    if IsCompleted and NodeID ~= DisableNodeID then
      local node_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable, NodeID)
      if node_cfg then
        CurPercent = CurPercent + node_cfg.Percent
      end
    end
  end
  return CurPercent
end

return c_UMG_Hunt_Progress_Feedback
