local c_UMG_CompendiumUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local COMPENDIUM_ENTRANCE_RED_DOT_INFO = {
  {
    WidgetName = "Entrance_Information",
    CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book,
    NeedGroupNode = false
  },
  {
    WidgetName = "Entrance_Book",
    CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip,
    NeedGroupNode = true
  }
}

function c_UMG_CompendiumUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Equipment_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Equipment_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Information_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Information_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Book_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Entrance_Book_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CompendiumUIMainSystem = self:GetSubModuleSystem("CompendiumUIMainSystem")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EntranceBtnEvents = {}
  self.EntranceWidgetNames = self.ParentSubModule.SubModuleConfig.EntranceWidgetList.WidgetList
  self:BindEntranceBtnEvents()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.CompendiumModule = self:GetOtherSubModule("Compendium")
  self.EntranceRedDotRegisterIDMap = {}
end

function c_UMG_CompendiumUI_Main:OnUnInitialize()
  self:_UnRegisterRedDotWidget()
  self:UnBindEntranceBtnEvents()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.EntranceRedDotRegisterIDMap = {}
  self.CompendiumModule = nil
  self.RedDotUIModule = nil
end

function c_UMG_CompendiumUI_Main:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1012000000)
  self:RefreshMainUI()
  self:_RegisterRedDotWidget()
  self:UpdateAnimation()
  self:InitFocusTarget()
end

function c_UMG_CompendiumUI_Main:OnHidden()
  self:_UnRegisterRedDotWidget()
  self:PlayAnimation("Common_Out")
end

function c_UMG_CompendiumUI_Main:InitFocusTarget()
  local SwitcherParams, bDefaultFocus = self.CompendiumUIMainSystem:GetSwitcherParams(), true
  if SwitcherParams and SwitcherParams.SourceCompendiumType then
    local CompendiumOrder = self.CompendiumUIMainSystem:GetCompendiumOrderByType(SwitcherParams.SourceCompendiumType)
    if CompendiumOrder then
      local EntranceWidgetName = self.ParentSubModule.SubModuleConfig.EntranceWidgetList.WidgetList[CompendiumOrder]
      if EntranceWidgetName then
        local EntranceWidget = self.WidgetBP[EntranceWidgetName]
        if EntranceWidget then
          bDefaultFocus = false
          _SP.UIManager:SwitchFocus(EntranceWidget)
        end
      end
    end
  end
  if bDefaultFocus then
    local DefaultFocusWidget = self.WidgetBP.Entrance_Equipment
    if DefaultFocusWidget then
      _SP.UIManager:SwitchFocus(DefaultFocusWidget)
    end
  end
end

function c_UMG_CompendiumUI_Main:UpdateAnimation()
  local SwitcherParams = self.CompendiumUIMainSystem:GetSwitcherParams()
  if SwitcherParams and SwitcherParams.bBackToMain then
    self:StopAnimation("Common_In")
    self:PlayAnimation("Common_In_Normal", 0, 1, UE.EUMGSequencePlayMode.Forward, 1, true)
    return
  end
  self:PlayAnimation("Common_In")
end

function c_UMG_CompendiumUI_Main:RefreshMainUI()
  local EntranceWidgetList = self.ParentSubModule.SubModuleConfig.EntranceWidgetList
  if not self.CompendiumUIMainSystem then
    return
  end
  local CompendiumType2Contents = self.CompendiumUIMainSystem:GetCompendiumType2Contents()
  if _SP.SPUtil.CountTableNum(CompendiumType2Contents) <= 0 then
    return
  end
  for index, CompendiumData in pairs(CompendiumType2Contents) do
    local UnlockCount = CompendiumData.UnlockCount
    local ContentCount = _SP.SPUtil.CountTableNum(CompendiumData.ContentList)
    local EntranceName = EntranceWidgetList.WidgetList[CompendiumData.Order]
    local TxtNumWidgetName = string.format("%s_%s_Text", EntranceName, EntranceWidgetList.TxtNum)
    local TxtTitleWidgetName = string.format("%s_%s_Text", EntranceName, EntranceWidgetList.TxtTitle)
    local TxtNumText = UnlockCount <= 0 and ContentCount <= 0 and 1890000142 or string.format("%s/%s", UnlockCount, ContentCount)
    if type(TxtNumText) == "number" then
      self:SetWidgetLuaBindingLocalizedText(TxtNumWidgetName, TxtNumText)
    elseif "string" == type(TxtNumText) then
      self:SetWidgetLuaBindingValue(TxtNumWidgetName, TxtNumText)
    end
    self:SetWidgetLuaBindingLocalizedText(TxtTitleWidgetName, CompendiumData.Name)
    local ImgEntranceWidget = self.WidgetBP[EntranceName] and self.WidgetBP[EntranceName][EntranceWidgetList.ImgEntrance]
    if ImgEntranceWidget then
      self.IconLoader:LoadIcon(CompendiumData.Icon, self, self.OnLoadEntranceBtnTexture, ImgEntranceWidget)
    end
  end
end

function c_UMG_CompendiumUI_Main:BindEntranceBtnEvents()
  self:UnBindEntranceBtnEvents()
  for index, name in pairs(self.EntranceWidgetNames) do
    local Widget = self.WidgetBP[name]
    if Widget then
      self.EntranceBtnEvents[index] = {
        OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnEntranceBtnHovered, Widget),
        OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnEntranceBtnUnHovered, Widget),
        OnBtnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, self.OnEntranceBtnPressed, Widget),
        OnBtnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, self.OnEntranceBtnReleased, Widget)
      }
    end
  end
end

function c_UMG_CompendiumUI_Main:UnBindEntranceBtnEvents()
  for index, bindEvents in pairs(self.EntranceBtnEvents) do
    if _SP.SPUtil.CountTableNum(bindEvents) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnBtnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnBtnUnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnBtnPressed)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnBtnReleased)
    end
  end
  self.EntranceBtnEvents = {}
end

function c_UMG_CompendiumUI_Main:OnEntranceBtnHovered(DelegateID, Widget)
  if Widget then
    Widget:PlayAnimation(Widget.Hover)
  end
end

function c_UMG_CompendiumUI_Main:OnEntranceBtnUnHovered(DelegateID, Widget)
  if Widget then
    Widget:PlayAnimation(Widget.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_CompendiumUI_Main:OnEntranceBtnPressed(DelegateID, Widget)
  if Widget then
    Widget:PlayAnimation(Widget.Click)
  end
end

function c_UMG_CompendiumUI_Main:OnEntranceBtnReleased(DelegateID, Widget)
  if Widget then
    Widget:PlayAnimation(Widget.Click, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_CompendiumUI_Main:OnLoadEntranceBtnTexture(Image, Widget)
  if Image and Widget then
    local ImageMaterial = Widget:GetDynamicMaterial()
    if ImageMaterial then
      ImageMaterial:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_CompendiumUI_Main:BindEvent_Entrance_Equipment_Btn_ClickArea_OnClicked()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TrackDataReport_Compendium_Type_Click({
      CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Equipment
    })
  end
  self:ShowLockedContentToast()
end

function c_UMG_CompendiumUI_Main:BindEvent_Entrance_Information_Btn_ClickArea_OnClicked()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TrackDataReport_Compendium_Type_Click({
      CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book
    })
    ParentModule:SwitchCompendium(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Book)
  end
end

function c_UMG_CompendiumUI_Main:BindEvent_Entrance_Book_Btn_ClickArea_OnClicked()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TrackDataReport_Compendium_Type_Click({
      CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip
    })
    ParentModule:SwitchCompendium(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Gossip)
  end
end

function c_UMG_CompendiumUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local ParentModule = self:GetParentSubModule()
  if ParentModule then
    ParentModule:TryExitSystem()
  end
end

function c_UMG_CompendiumUI_Main:BindEvent_Btn_StayTuned_OnClicked()
  self:ShowLockedContentToast()
end

function c_UMG_CompendiumUI_Main:ShowLockedContentToast()
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule then
    PopupModule:ShowToastWidgetByID(1011200001)
  end
end

function c_UMG_CompendiumUI_Main:_RegisterRedDotWidget()
  if not self.RedDotUIModule or not self.CompendiumModule then
    return
  end
  self:_UnRegisterRedDotWidget()
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  for _, Info in ipairs(COMPENDIUM_ENTRANCE_RED_DOT_INFO) do
    local EntranceWidget = self.WidgetBP[Info.WidgetName]
    if EntranceWidget and EntranceWidget.RedDot then
      if Info.NeedGroupNode then
        local GroupIDs = self.CompendiumModule:GetCompendiumGroupIds(Info.CompendiumType) or {}
        for _, GroupID in ipairs(GroupIDs) do
          self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
            {
              RedDotConfigType = RedDotClientConfigType.Compendium_Type_Entrance,
              DynamicId = Info.CompendiumType
            },
            {
              RedDotConfigType = RedDotClientConfigType.Compendium_Group,
              DynamicId = GroupID
            }
          })
          local CompendiumIDs = self.CompendiumModule:GetCompendiumIdsInGroup(Info.CompendiumType, GroupID) or {}
          for _, CompendiumID in ipairs(CompendiumIDs) do
            self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
              {
                RedDotConfigType = RedDotClientConfigType.Compendium_Group,
                DynamicId = GroupID
              },
              {
                RedDotConfigType = RedDotClientConfigType.Compendium_New,
                DynamicId = CompendiumID
              }
            })
          end
        end
      else
        local CompendiumIDs = self.CompendiumModule:GetCompendiumIdsByType(Info.CompendiumType) or {}
        for _, CompendiumID in ipairs(CompendiumIDs) do
          self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
            {
              RedDotConfigType = RedDotClientConfigType.Compendium_Type_Entrance,
              DynamicId = Info.CompendiumType
            },
            {
              RedDotConfigType = RedDotClientConfigType.Compendium_Group
            },
            {
              RedDotConfigType = RedDotClientConfigType.Compendium_New,
              DynamicId = CompendiumID
            }
          })
        end
      end
      self.EntranceRedDotRegisterIDMap[Info.CompendiumType] = self.RedDotUIModule:RegisterRedDotWidget(RedDotClientConfigType.Compendium_Type_Entrance, EntranceWidget.RedDot, Info.CompendiumType)
    end
  end
end

function c_UMG_CompendiumUI_Main:_UnRegisterRedDotWidget()
  if not self.RedDotUIModule then
    return
  end
  for CompendiumType, RegisterID in pairs(self.EntranceRedDotRegisterIDMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.EntranceRedDotRegisterIDMap[CompendiumType] = nil
  end
end

return c_UMG_CompendiumUI_Main
