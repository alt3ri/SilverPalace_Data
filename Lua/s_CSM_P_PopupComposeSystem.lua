local s_CSM_P_PopupComposeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PopupComposeSystem:OpenComposeCreaturePopup(NewCreatureID, OldCreatureData)
  local ComposeCreature_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Popup_Compose")
  if ComposeCreature_Lua then
    ComposeCreature_Lua:SetComposeCreature(NewCreatureID, OldCreatureData)
  end
end

function s_CSM_P_PopupComposeSystem:OnConstruct(waitingList)
end

function s_CSM_P_PopupComposeSystem:OnInitialize(waitingList)
  self.ViewModel = self.ParentSubModule:GetViewModel()
end

function s_CSM_P_PopupComposeSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_PopupComposeSystem:OnActive()
end

function s_CSM_P_PopupComposeSystem:OnClear(waitingList)
end

function s_CSM_P_PopupComposeSystem:OnUnInitialize()
end

return s_CSM_P_PopupComposeSystem
