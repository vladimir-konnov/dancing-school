class User < ApplicationRecord
  MAIN_ADMIN_USER_EMAIL = 'admin@dandance.com'.freeze
  SECOND_ADMIN_USER_EMAIL = 'e11ka@yandex.ru'.freeze
  THIRD_ADMIN_USER_EMAIL = 'artemgorbunov7@gmail.com'.freeze
  SUPER_ADMINS_GROUP = [MAIN_ADMIN_USER_EMAIL, SECOND_ADMIN_USER_EMAIL, THIRD_ADMIN_USER_EMAIL].freeze

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable,
         :confirmable, :lockable, :masqueradable
  has_many :subscriptions_created, class_name: 'Subscription', inverse_of: :creator
  has_and_belongs_to_many :roles, class_name: 'Role', inverse_of: :users, join_table: :users_roles
  has_and_belongs_to_many :lessons, inverse_of: :teachers, foreign_key: :user_id
  has_and_belongs_to_many :styles, class_name: 'Style', inverse_of: :teachers

  after_create { |user| user.roles << Role.teacher }

  validates_presence_of :firstname, :lastname
  validates_inclusion_of :banned, in: [true, false]

  scope :ordinary_users, -> { where.not(email: MAIN_ADMIN_USER_EMAIL) }
  scope :not_hidden, -> { where(hidden: false) }

  def name
    "#{firstname} #{lastname}"
  end

  def admin?
    has_role?('admin')
  end

  def teacher?
    has_role?('teacher') || admin?
  end

  def has_role?(role)
    roles.exists?(name: role)
  end

  def administrator_user?
    SUPER_ADMINS_GROUP.include? email
  end

  def self.superadmin
    User.where(email: MAIN_ADMIN_USER_EMAIL).first
  end
end
