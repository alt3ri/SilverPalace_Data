local ProfilerUtil = {}
ProfilerUtil.__index = ProfilerUtil

function ProfilerUtil:__init(tag)
  _SP.SPUtil.BeginProfile(tag)
end

function ProfilerUtil:__close()
  _SP.SPUtil.EndProfile()
end

function ProfilerUtil.__call(_, name)
  local self = setmetatable({}, ProfilerUtil)
  self:__init(name)
  return self
end

return setmetatable(ProfilerUtil, ProfilerUtil)
