class AuthMutations {
  // Generate customer token (login)
  static const String generateCustomerToken = '''
    mutation generateCustomerToken(\$email: String!, \$password: String!) {
      generateCustomerToken(
        email: \$email
        password: \$password
      ) {
        token
      }
    }
  ''';

  // Create customer account (register)
  static const String createCustomer = '''
    mutation createCustomer(
      \$firstname: String!
      \$lastname: String!
      \$email: String!
      \$password: String!
    ) {
      createCustomer(
        input: {
          firstname: \$firstname
          lastname: \$lastname
          email: \$email
          password: \$password
        }
      ) {
        customer {
          id
          firstname
          lastname
          email
        }
      }
    }
  ''';

  // Revoke customer token (logout)
  static const String revokeCustomerToken = '''
    mutation revokeCustomerToken {
      revokeCustomerToken {
        result
      }
    }
  ''';

  // Request password reset email
  static const String requestPasswordResetEmail = '''
    mutation requestPasswordResetEmail(\$email: String!) {
      requestPasswordResetEmail(
        email: \$email
      )
    }
  ''';

  // Reset password with token
  static const String resetPassword = '''
    mutation resetPassword(
      \$email: String!
      \$resetPasswordToken: String!
      \$newPassword: String!
    ) {
      resetPassword(
        email: \$email
        resetPasswordToken: \$resetPasswordToken
        newPassword: \$newPassword
      )
    }
  ''';

  // Change customer password
  static const String changeCustomerPassword = '''
    mutation changeCustomerPassword(
      \$currentPassword: String!
      \$newPassword: String!
    ) {
      changeCustomerPassword(
        currentPassword: \$currentPassword
        newPassword: \$newPassword
      ) {
        id
        email
      }
    }
  ''';

  // Update customer information
  static const String updateCustomer = '''
    mutation updateCustomer(
      \$firstname: String
      \$lastname: String
      \$email: String
    ) {
      updateCustomer(
        input: {
          firstname: \$firstname
          lastname: \$lastname
          email: \$email
        }
      ) {
        customer {
          id
          firstname
          lastname
          email
        }
      }
    }
  ''';
}
