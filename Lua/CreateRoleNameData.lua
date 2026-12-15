local CreateRoleNameData = {}
CreateRoleNameData.__metatable = false
CreateRoleNameData.__index = CreateRoleNameData

function CreateRoleNameData:__newindex(key, value)
  _SP.Logger.LogWarn("[CreateRoleNameData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function CreateRoleNameData:__tostring()
  return self.Text
end

function CreateRoleNameData.New()
  local instance = setmetatable({
    Text = "",
    IsValid = false,
    Tips = ""
  }, CreateRoleNameData)
  return instance
end

function CreateRoleNameData:SetText(text)
  if type(text) ~= "string" then
    return false
  end
  self.Text = text
  self.IsValid = false
  self.Tips = ""
  return true
end

return CreateRoleNameData
