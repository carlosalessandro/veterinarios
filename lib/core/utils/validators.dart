/// Validadores reutilizaveis de formulario. Retornam null quando valido.
abstract final class Validators {
  static String? required(String? value, {String field = 'Campo'}) {
    if (value == null || value.trim().isEmpty) return '$field e obrigatorio';
    return null;
  }

  static String? email(String? value) {
    final erro = required(value, field: 'E-mail');
    if (erro != null) return erro;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(value!.trim()) ? null : 'E-mail invalido';
  }

  static String? phone(String? value) {
    final erro = required(value, field: 'Telefone');
    if (erro != null) return erro;
    final digits = value!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 11) {
      return 'Telefone invalido';
    }
    return null;
  }

  /// Nome de usuario do login: sem espacos, sem @ (ex.: `admin`).
  static String? usuario(String? value) {
    final erro = required(value, field: 'Usuario');
    if (erro != null) return erro;
    final regex = RegExp(r'^[a-zA-Z0-9._-]{3,}$');
    return regex.hasMatch(value!.trim())
        ? null
        : 'Usuario invalido (min. 3 letras, sem espacos ou @)';
  }

  /// Campo da tela de login: aceita usuario OU e-mail (cadastros antigos).
  static String? login(String? value) {
    if (value != null && value.trim().contains('@')) return email(value);
    return usuario(value);
  }

  static String? password(String? value) {
    final erro = required(value, field: 'Senha');
    if (erro != null) return erro;
    return value!.length < 6 ? 'Senha deve ter ao menos 6 caracteres' : null;
  }
}
