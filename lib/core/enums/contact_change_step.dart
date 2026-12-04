/// Where the change email / phone sheet is: entering the new value, then
/// (phone only) the code sent to it.
enum ContactChangeStep {
  enterValue,
  verifyCode;

  bool get isVerifyCode => this == verifyCode;
}
