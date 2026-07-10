module MembersHelper
  # "Address 1 Address 2, City, ST xxxxx" — assignment's format, blank Address 2 handled
  # @param member [Member]
  # @return [String]
  def formatted_address(member)
    street = [member.address1, member.address2].compact_blank.join(" ")
    "#{street}, #{member.city}, #{member.state} #{member.zip}"
  end
end
