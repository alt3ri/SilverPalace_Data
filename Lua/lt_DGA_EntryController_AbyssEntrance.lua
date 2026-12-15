local lt_DGUI_EntryController_AbyssEntrance = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuide/Controller/EntryController/lt_DG_EntryController_Base")

function lt_DGUI_EntryController_AbyssEntrance:OnConstruct_Extend(AbyssID)
  self.AbyssID = AbyssID
  self.RedTimeInSeconds = 86400
  self.AbyssSystem = self.ParentController.AbyssSystem
  self.AbyssUIConfig = self.AbyssSystem:GetAbyssUIConfigByAbyssID(AbyssID)
  self.RewardItemHandleList = {}
  self.RewardEntryHandleMap = {}
  self.ImageHandleList = {}
  self.HandleList = {}
  self:InitData()
end

function lt_DGUI_EntryController_AbyssEntrance:OnDestruct_Extend()
end

function lt_DGUI_EntryController_AbyssEntrance:BindDelegate()
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Item.BP_OnEntryInitialized, self, self.OnEntryInitialized_Reward)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Item.BP_OnEntryReleased, self, self.OnEntryReleased_Reward)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Click.OnClicked, self, self.OnButtonClicked_Btn_ClickArea)
end

function lt_DGUI_EntryController_AbyssEntrance:UnBindDelegate()
  for _, Handle in pairs(self.HandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.HandleList = {}
  for _, Handle in pairs(self.RewardItemHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.RewardItemHandleList = {}
  for _, Handle in pairs(self.RewardEntryHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.RewardEntryHandleMap = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
end

function lt_DGUI_EntryController_AbyssEntrance:InitData()
  self.CurProgress, self.MaxProgress = self.AbyssSystem:GetAbyssProgressInfoByAbyssID(self.AbyssID)
  self.CurStarCount, self.MaxStarCount = self.AbyssSystem:GetAbyssStarInfoByAbyssID(self.AbyssID)
  self.bIsLock = self.AbyssSystem:IsAbyssLock(self.AbyssID)
  self.bShowCountdown = self.AbyssSystem:IsAbyssHasCountdown(self.AbyssID)
  self.RewardInfoList = self.AbyssSystem:GetRewardInfoListByAbyssID(self.AbyssID)
end

function lt_DGUI_EntryController_AbyssEntrance:InitView()
  self.bIsOutOfTime = false
  self.WidgetBP.List_Item:BP_ResetItems(#self.RewardInfoList)
  self.WidgetBP.Text_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000108))
  self.WidgetBP.Txt_Deco1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000106))
  self.WidgetBP.Txt_Deco2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000107))
  self.WidgetBP.Txt_Num:SetText(self.CurProgress)
  self.WidgetBP.Txt_Num2:SetText(self.MaxProgress)
  self.WidgetBP.Txt_Num3:SetText(self.CurStarCount)
  self.WidgetBP.Txt_Num4:SetText(self.MaxStarCount)
  if self.bIsLock then
    self.WidgetBP.Btn_Click:SetIsEnabled(false)
  else
    self.WidgetBP.Btn_Click:SetIsEnabled(true)
  end
  if self.bShowCountdown then
    self:RefreshCountdown()
    self.WidgetBP.Txt_Title_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000105))
  else
    self.WidgetBP.Txt_Title_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000104))
  end
end

function lt_DGUI_EntryController_AbyssEntrance:RefreshCountdown()
  if not self.WidgetBP or not self.bShowCountdown then
    return
  end
  local RemainingTimeInSeconds = self.AbyssSystem:GetRemainingTimeInSeconds(self.AbyssID)
  local CountdownText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(RemainingTimeInSeconds, 3, 1880000200)
  if RemainingTimeInSeconds <= 0 then
    self.bIsOutOfTime = true
    self.WidgetBP.Panel_TimeCountdown:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Click:SetIsEnabled(false)
  else
    self.bIsOutOfTime = false
    self.WidgetBP.Panel_TimeCountdown:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if not self.bIsLock then
      self.WidgetBP.Btn_Click:SetIsEnabled(true)
    end
    self.WidgetBP.Text_Time:SetText(CountdownText)
  end
end

function lt_DGUI_EntryController_AbyssEntrance:OnEntryInitialized_Reward(DelegateID, WidgetIndex, Widget)
  self:SetRewardItemBP(Widget, WidgetIndex)
  self.RewardEntryHandleMap[WidgetIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnButtonClicked_RewardItem, WidgetIndex)
end

function lt_DGUI_EntryController_AbyssEntrance:OnEntryReleased_Reward(DelegateID, WidgetIndex)
  if self.RewardEntryHandleMap[WidgetIndex + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardEntryHandleMap[WidgetIndex + 1])
    self.RewardEntryHandleMap[WidgetIndex + 1] = nil
  end
end

function lt_DGUI_EntryController_AbyssEntrance:SetRewardItemBP(WidgetBP, WidgetIndex)
  local RewardInfo = self.RewardInfoList[WidgetIndex + 1]
  self.RewardItemHandleList[#self.RewardItemHandleList + 1] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, WidgetBP, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardInfo.ItemID, tostring(RewardInfo.ItemNum), nil, true)
end

function lt_DGUI_EntryController_AbyssEntrance:OnButtonClicked_RewardItem(DelegateID, WidgetIndex)
  self.ParentController:OpenRewardItemTip(self.AbyssID, WidgetIndex + 1)
end

function lt_DGUI_EntryController_AbyssEntrance:OnButtonClicked_Btn_ClickArea(DelegateID)
  if self.bIsLock then
    local AbyssDataConfig = self.AbyssSystem:GetAbyssDataConfigByAbyssID(self.AbyssID)
    if not AbyssDataConfig or not AbyssDataConfig.Condition then
      _SP.Logger.LogWarn("P_AbyssTable Condition is nil,AbyssID is %s", tostring(self.AbyssID))
      return
    end
    local global_event_module = self.AbyssSystem:GetOtherSubModule("GlobalEvent")
    local trans_id, params
    if nil ~= global_event_module then
      trans_id, params = global_event_module:GetUnlockConditionUnFinishDesc(AbyssDataConfig.Condition, true)
    end
    if trans_id then
      local PopupModule = self.AbyssSystem:GetOtherSubModule("Popup")
      if PopupModule then
        if type(params) == "table" and #params > 0 then
          PopupModule:ShowToastWidgetByID(trans_id, nil, table.unpack(params))
        else
          PopupModule:ShowToastWidgetByID(trans_id)
        end
      end
    else
      local PopupModule = self.AbyssSystem:GetOtherSubModule("Popup")
      if PopupModule then
        PopupModule:ShowToastWidgetByID(1000100001)
      end
      _SP.Logger.LogWarn("P_UnlockConditionTable UnFinishDesc is nil,ConditionID is %s", tostring(AbyssDataConfig.Condition))
    end
  elseif self.bIsOutOfTime then
    local popup = self.AbyssSystem:GetOtherSubModule("Popup")
    if popup then
      popup:ShowToastWidgetByID(1010700122)
    end
  else
    local AbyssData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AbyssTable, self.AbyssID)
    if AbyssData and AbyssData.SystemJumpID then
      _SP.SystemFunctionController:ExecuteSystemJump(AbyssData.SystemJumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
      local RedDotUIModule = self.AbyssSystem:GetOtherSubModule("RedDotUI")
      if RedDotUIModule then
        RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_AbyssID, {
          self.AbyssID
        })
        RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_RotationOpen_New, {
          self.AbyssID
        })
      end
    else
      _SP.Logger.LogWarn("C_AbyssTable SystemJumpID is invalid, AbyssID is", self.AbyssID)
    end
  end
end

return lt_DGUI_EntryController_AbyssEntrance
