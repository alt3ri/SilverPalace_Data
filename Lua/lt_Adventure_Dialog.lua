local lt_Adventure_Dialog = {}

function lt_Adventure_Dialog:OnConstruct(parentSystem, DialogID, ContentID, NextContentID)
  self.AdvContentTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvContentTable)
  self.AdvDialogTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvDialogTable)
  local dialogInfo = self.AdvDialogTbl_P[DialogID]
  self.ParentSystem = parentSystem
  self.ContentID = ContentID
  self.DialogID = dialogInfo.ID
  self.Speaker = dialogInfo.Speaker
  self.SpeakerType = dialogInfo.SpeakerType
  self.Content = dialogInfo.Content
  self.IsRead = false
  self.DialogType = _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog
  self.NextContentID = NextContentID and NextContentID[1] or 0
  self.NextDialogID = dialogInfo.NextID or 0
  self.IsLastDialog = false
  if 0 == self.NextDialogID then
    self.IsLastDialog = true
    local nextContentInfo = self.AdvContentTbl_P[self.NextContentID]
    if nextContentInfo and nextContentInfo.Type == _SP.DataManager.DataEnumTypeConfig.ContentType.Dialog then
      self.NextDialogID = nextContentInfo.DialogID[1]
    end
  end
end

function lt_Adventure_Dialog:IsDialog()
  return true
end

function lt_Adventure_Dialog:IsRead()
  return self.IsRead
end

function lt_Adventure_Dialog:MarkAsRead()
  self.IsRead = true
end

function lt_Adventure_Dialog:GetDialogID()
  return self.DialogID
end

function lt_Adventure_Dialog:GetContentID()
  return self.ContentID
end

function lt_Adventure_Dialog:GetNextContent()
  return self.NextContentID
end

function lt_Adventure_Dialog:GetNextDialogID()
  return self.NextDialogID
end

function lt_Adventure_Dialog:IsContentLastDialog()
  return self.IsLastDialog
end

function lt_Adventure_Dialog:CheckSelectedOption()
  return true
end

return lt_Adventure_Dialog
