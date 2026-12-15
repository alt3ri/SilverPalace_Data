local s_CSM_S_Dialogue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_Dialogue:OnConstruct(waitingList)
end

function s_CSM_S_Dialogue:OnInitialize(waitingList)
  self.registId1 = self.ParentSubModule.SubSystems.ScenarioUISys.OnShowOneLine:Register(self, self.ShowOneLine)
  self.ShowOneLineEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ShowSpeakerEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ShowLineEndEvent = _SP.DeclarationUtil.LuaDelegate()
  self.ShowSpeakerHadeIconEvent = _SP.DeclarationUtil.LuaDelegate()
end

function s_CSM_S_Dialogue:OnActive()
end

function s_CSM_S_Dialogue:OnCoreTick(deltaTime)
  self.ShowLineEndEvent:ExecuteIfBind()
end

function s_CSM_S_Dialogue:ShowOneLine(line)
  if line.LineID ~= nil then
    self.ShowOneLineEvent:Broadcast(line.text, line.LineID, line.ContentTime, line.ContentTimeScale)
    self.ShowSpeakerEvent:Broadcast(line.speaker, line.LineID)
  else
    self.ShowOneLineEvent:Broadcast(line.text, nil, line.ContentTime, line.ContentTimeScale)
    self.ShowSpeakerEvent:Broadcast(line.speaker)
  end
  self.ShowSpeakerHadeIconEvent:ExecuteIfBind(line.HeadIcon)
end

function s_CSM_S_Dialogue:OnClear(waitingList)
end

function s_CSM_S_Dialogue:OnUnInitialize()
  self.ParentSubModule.SubSystems.ScenarioUISys.OnShowOneLine:UnRegister(self.registId1)
end

return s_CSM_S_Dialogue
