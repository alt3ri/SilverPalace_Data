local lt_CSM_PUI_TabDefaultController = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Tab/lt_CSM_PUI_TabControllerBase")

function lt_CSM_PUI_TabDefaultController:OnConstruct_Extend()
  self.EntryControllerMap = {}
  if self.WidgetBP.List_Tab then
    self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Tab.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  end
end

function lt_CSM_PUI_TabDefaultController:OnDestruct_Extend()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnEntryInitializedHandle)
  self:ClearEntryController()
end

function lt_CSM_PUI_TabDefaultController:UpdateTab()
  if self.WidgetBP.List_Tab then
    self:ClearEntryController()
    self.WidgetBP.List_Tab:BP_SetListItems(#self.TabInfoList)
  end
end

function lt_CSM_PUI_TabDefaultController:SelectTab(TabName)
  if TabName ~= self.CurSelectTabName then
    if self.CurSelectTabName then
      local EntryController = self.EntryControllerMap[self.CurSelectTabName]
      if EntryController then
        EntryController:SelectEntry(false)
      end
    end
    self.CurSelectTabName = TabName
    if self.CurSelectTabName then
      local EntryController = self.EntryControllerMap[TabName]
      if EntryController then
        EntryController:SelectEntry(true)
      end
    end
    self.OnTabSelected:ExecuteIfBind(self.CurSelectTabName)
    return true
  end
  return false
end

function lt_CSM_PUI_TabDefaultController:ClearEntryController()
  for _, EntryController in pairs(self.EntryControllerMap) do
    if EntryController then
      EntryController:OnDestruct()
    end
  end
  self.EntryControllerMap = {}
end

function lt_CSM_PUI_TabDefaultController:OnInputDeviceChanged(InputDeviceType)
  if 1 == InputDeviceType then
    self.WidgetBP.SPRichTextBlock_Left:SetText("")
    self.WidgetBP.SPRichTextBlock_Right:SetText("")
  elseif 2 == InputDeviceType then
    self.WidgetBP.SPRichTextBlock_Left:SetText("<img id=\"Gamepad_LeftShoulder\" width=\"50\" height=\"68\" stretch=\"Fill\"/>")
    self.WidgetBP.SPRichTextBlock_Right:SetText("<img id=\"Gamepad_RightShoulder\" width=\"50\" height=\"68\" stretch=\"Fill\"/>")
  else
    self.WidgetBP.SPRichTextBlock_Left:SetText("")
    self.WidgetBP.SPRichTextBlock_Right:SetText("")
  end
end

function lt_CSM_PUI_TabDefaultController:OnEntryInitialized(DelegateID, DataIndex, Widget)
  local TabInfo = self.TabInfoList[DataIndex + 1]
  if not TabInfo then
    return
  end
  local EntryController = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Tab/EntryController/lt_CSM_PUI_TabDefaultEntryController").New(self, Widget, TabInfo)
  self.EntryControllerMap[TabInfo.TabName] = EntryController
end

return lt_CSM_PUI_TabDefaultController
