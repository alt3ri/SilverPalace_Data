local s_UINT_FNW_WantedGemChain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_WantedGemChain:OnConstruct()
  self.FullResponseResult = 0
  self.FullEvolveEdges = {}
  self.FullMergeEdges = {}
  self.bHoldFullResponse = false
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_CHAIN_RSP.cmd, self, self.OnFullRequest)
end

function s_UINT_FNW_WantedGemChain:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_GEM_CHAIN_RSP.cmd)
  self.FullEvolveEdges = nil
  self.FullMergeEdges = nil
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
end

function s_UINT_FNW_WantedGemChain:Reset()
  self.FullResponseResult = 0
  self.FullEvolveEdges = {}
  self.FullMergeEdges = {}
  self.bHoldFullResponse = false
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
end

function s_UINT_FNW_WantedGemChain:SetFullResponse(Result, EvolveEdges, MergeEdges)
  self.FullResponseResult = tonumber(Result) or 0
  self.FullEvolveEdges = _SP.DeepCopyTable(EvolveEdges or {}, {})
  self.FullMergeEdges = _SP.DeepCopyTable(MergeEdges or {}, {})
end

function s_UINT_FNW_WantedGemChain:SetHoldFullResponse(bHold)
  self.bHoldFullResponse = true == bHold
end

function s_UINT_FNW_WantedGemChain:BuildFullResponseMessage()
  return {
    result = self.FullResponseResult,
    gem_chain = {
      evolve_edges = _SP.DeepCopyTable(self.FullEvolveEdges, {}),
      merge_edges = _SP.DeepCopyTable(self.FullMergeEdges, {})
    }
  }
end

function s_UINT_FNW_WantedGemChain:ReleaseFullResponse()
  local Receiver = self.PendingFullResponseReceiver
  local Callback = self.PendingFullResponseCallback
  if not Receiver or type(Callback) ~= "function" then
    return false
  end
  self.PendingFullResponseReceiver = nil
  self.PendingFullResponseCallback = nil
  self.bHoldFullResponse = false
  self.ParentSubModule:Call(Receiver, Callback, self:BuildFullResponseMessage())
  return true
end

function s_UINT_FNW_WantedGemChain:NotifyFullResponse()
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_WANTED_GEM_CHAIN_RSP, self:BuildFullResponseMessage())
end

function s_UINT_FNW_WantedGemChain:NotifyIncrement(EvolveEdge, MergeEdge)
  local Message = {}
  if EvolveEdge then
    Message.evolve_edge = _SP.DeepCopyTable(EvolveEdge, {})
  end
  if MergeEdge then
    Message.merge_edge = _SP.DeepCopyTable(MergeEdge, {})
  end
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_WANTED_GEM_CHAIN_UPDATE_NTF, Message)
end

function s_UINT_FNW_WantedGemChain:OnFullRequest(LuaObject, Callback, Body)
  if self.bHoldFullResponse then
    self.PendingFullResponseReceiver = LuaObject
    self.PendingFullResponseCallback = Callback
    return
  end
  self.ParentSubModule:Call(LuaObject, Callback, self:BuildFullResponseMessage())
end

return s_UINT_FNW_WantedGemChain
