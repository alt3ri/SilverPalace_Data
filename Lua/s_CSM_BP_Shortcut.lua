local s_CSM_BP_Shortcut = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BP_Shortcut:OnConstruct()
  self.OnCoreTickMultiDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurActiveUICount = 0
end

function s_CSM_BP_Shortcut:OnInitialize()
  self.UIGraphicHandBook = self:GetOtherSubModule("UIGraphicHandBook")
  if self.UIGraphicHandBook then
    self.ShortcutManager = self.UIGraphicHandBook:GetSubModuleSystem("ShortcutManager")
    self:RegisterGuideDelegate()
  end
  self.bOnShortcut = false
  self.CurActiveUICount = 0
end

function s_CSM_BP_Shortcut:OnUnInitialize()
  if self.UIGraphicHandBook then
    self:UnRegisterGuideDelegate()
  end
end

function s_CSM_BP_Shortcut:OnActive()
  self:UpdateStaticText()
end

function s_CSM_BP_Shortcut:RegisterGuideDelegate()
  if self.ShortcutManager then
    self.ShortcutStartHandle = self.ShortcutManager:RegisterGuideStartDelegate(self, self.OnGuideShortcutStart)
    self.ShortcutStopHandle = self.ShortcutManager:RegisterGuideStopDelegate(self, self.OnGuideShortcutStop)
  end
end

function s_CSM_BP_Shortcut:UnRegisterGuideDelegate()
  if self.ShortcutManager then
    self.ShortcutManager:UnRegisterGuideStartDelegate(self.ShortcutStartHandle)
    self.ShortcutManager:UnRegisterGuideStopDelegate(self.ShortcutStopHandle)
  end
end

function s_CSM_BP_Shortcut:UpdateStaticText()
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("ShortcutButtonText", 1000012113)
end

function s_CSM_BP_Shortcut:OnCoreTick(DeltaTime)
  self.OnCoreTickMultiDelegate:Broadcast(DeltaTime)
end

function s_CSM_BP_Shortcut:UpdateProgressBar()
  if self.bOnShortcut then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ShortcutPercent", 1 - self.ShortcutManager:GetTimeElapsedPercent())
  end
end

function s_CSM_BP_Shortcut:OnGuideShortcutStop(GuideID, GuideInfo, Reason, ReasonParam)
  self.bOnShortcut = false
  self.CurActiveUICount = self.CurActiveUICount - 1
end

function s_CSM_BP_Shortcut:OnGuideShortcutStart(ShortCut_GuideID, PopUp_GuideInfo)
  self.bOnShortcut = true
  self.CurActiveUICount = self.CurActiveUICount + 1
  local BottomPopupModule = self.ParentSubModule
  if not BottomPopupModule then
    _SP.Logger.LogError("s_CSM_BP_Shortcut:OnGuideShortcutStart : BottomPopupModule is nil")
    return
  end
  local Info = {
    TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.Guide,
    Data = {GuideID = ShortCut_GuideID, GuideInfo = PopUp_GuideInfo},
    WaitingTime = PopUp_GuideInfo.MaxDuration,
    TimeoutCallback = function()
      if self.ShortcutManager then
        if PopUp_GuideInfo and PopUp_GuideInfo.ID then
          self.ShortcutManager:OnGuideComplete(PopUp_GuideInfo.ID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout)
        else
          self.ShortcutManager:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout)
        end
      end
    end
  }
  BottomPopupModule:PushNewTip(Info)
end

return s_CSM_BP_Shortcut
