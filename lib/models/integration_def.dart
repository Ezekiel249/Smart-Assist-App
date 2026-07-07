import 'package:flutter/material.dart';

class IntegrationField {
  final String key;
  final String label;
  final String hint;
  final bool obscure;
  final TextInputType keyboardType;
  final String? helperText;

  const IntegrationField({
    required this.key,
    required this.label,
    required this.hint,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.helperText,
  });
}

class IntegrationDef {
  final String id;
  final String name;
  final String description;
  final String category;
  final IconData icon;
  final Color color;
  final List<IntegrationField> fields;
  final List<String> capabilities;

  const IntegrationDef({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.color,
    required this.fields,
    required this.capabilities,
  });
}

final List<IntegrationDef> allIntegrations = [
  // ── Communication ──────────────────────────────────────
  IntegrationDef(
    id: 'gmail',
    name: 'Gmail',
    description: 'Send and read emails using your Google account. The AI can compose, reply, and organise your inbox.',
    category: 'Communication',
    icon: Icons.mail_rounded,
    color: Color(0xFFEA4335),
    capabilities: ['Send emails', 'Read inbox', 'Auto-reply', 'Label & organise'],
    fields: [
      IntegrationField(
        key: 'email',
        label: 'Gmail Address',
        hint: 'you@gmail.com',
        keyboardType: TextInputType.emailAddress,
      ),
      IntegrationField(
        key: 'app_password',
        label: 'App Password',
        hint: 'xxxx xxxx xxxx xxxx',
        obscure: true,
        helperText: 'Generate at myaccount.google.com → Security → App passwords',
      ),
    ],
  ),

  IntegrationDef(
    id: 'google_calendar',
    name: 'Google Calendar',
    description: 'Schedule meetings, block time, and manage your calendar automatically.',
    category: 'Productivity',
    icon: Icons.calendar_month_rounded,
    color: Color(0xFF1A73E8),
    capabilities: ['Create events', 'Check availability', 'Send invites', 'Reminders'],
    fields: [
      IntegrationField(
        key: 'email',
        label: 'Google Account Email',
        hint: 'you@gmail.com',
        keyboardType: TextInputType.emailAddress,
      ),
      IntegrationField(
        key: 'calendar_id',
        label: 'Calendar ID',
        hint: 'primary',
        helperText: 'Use "primary" for your main calendar or paste a specific calendar ID',
      ),
      IntegrationField(
        key: 'api_key',
        label: 'API Key',
        hint: 'AIzaSy...',
        obscure: true,
        helperText: 'From Google Cloud Console → APIs & Services → Credentials',
      ),
    ],
  ),

  IntegrationDef(
    id: 'slack',
    name: 'Slack',
    description: 'Post messages, read channels, and trigger workflows from Slack.',
    category: 'Communication',
    icon: Icons.tag_rounded,
    color: Color(0xFF4A154B),
    capabilities: ['Send messages', 'Read channels', 'Create reminders', 'Manage channels'],
    fields: [
      IntegrationField(
        key: 'workspace',
        label: 'Workspace Name',
        hint: 'my-company',
      ),
      IntegrationField(
        key: 'bot_token',
        label: 'Bot Token',
        hint: 'xoxb-...',
        obscure: true,
        helperText: 'From api.slack.com → Your Apps → OAuth & Permissions',
      ),
      IntegrationField(
        key: 'default_channel',
        label: 'Default Channel',
        hint: '#general',
      ),
    ],
  ),

  IntegrationDef(
    id: 'whatsapp',
    name: 'WhatsApp Business',
    description: 'Send and receive WhatsApp messages using the Business API.',
    category: 'Communication',
    icon: Icons.chat_rounded,
    color: Color(0xFF25D366),
    capabilities: ['Send messages', 'Message templates', 'Auto-reply', 'Broadcast'],
    fields: [
      IntegrationField(
        key: 'phone_number_id',
        label: 'Phone Number ID',
        hint: '1234567890',
        keyboardType: TextInputType.number,
        helperText: 'Found in Meta for Developers → WhatsApp → API Setup',
      ),
      IntegrationField(
        key: 'access_token',
        label: 'Access Token',
        hint: 'EAAGm...',
        obscure: true,
      ),
      IntegrationField(
        key: 'verify_token',
        label: 'Webhook Verify Token',
        hint: 'my_verify_token',
        helperText: 'A secret string you define for webhook verification',
      ),
    ],
  ),

  IntegrationDef(
    id: 'twilio',
    name: 'Twilio SMS',
    description: 'Send SMS and make calls programmatically via Twilio.',
    category: 'Communication',
    icon: Icons.sms_rounded,
    color: Color(0xFFF22F46),
    capabilities: ['Send SMS', 'Receive SMS', 'Voice calls', 'Bulk messaging'],
    fields: [
      IntegrationField(
        key: 'account_sid',
        label: 'Account SID',
        hint: 'ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
        obscure: true,
      ),
      IntegrationField(
        key: 'auth_token',
        label: 'Auth Token',
        hint: 'your_auth_token',
        obscure: true,
      ),
      IntegrationField(
        key: 'phone_number',
        label: 'Twilio Phone Number',
        hint: '+12125551234',
        keyboardType: TextInputType.phone,
      ),
    ],
  ),

  // ── Productivity ───────────────────────────────────────
  IntegrationDef(
    id: 'notion',
    name: 'Notion',
    description: 'Read and write to your Notion workspace — pages, databases, and more.',
    category: 'Productivity',
    icon: Icons.article_rounded,
    color: Color(0xFF000000),
    capabilities: ['Create pages', 'Update databases', 'Query content', 'Log notes'],
    fields: [
      IntegrationField(
        key: 'api_key',
        label: 'Integration Token',
        hint: 'secret_...',
        obscure: true,
        helperText: 'From notion.so/my-integrations → New integration',
      ),
      IntegrationField(
        key: 'database_id',
        label: 'Database ID',
        hint: '32-character ID from the database URL',
        helperText: 'Open database → Share → Copy link → extract the ID',
      ),
    ],
  ),

  IntegrationDef(
    id: 'airtable',
    name: 'Airtable',
    description: 'Sync records, trigger automations, and query your Airtable bases.',
    category: 'Productivity',
    icon: Icons.table_chart_rounded,
    color: Color(0xFF18BFFF),
    capabilities: ['Read records', 'Create records', 'Update fields', 'Trigger automations'],
    fields: [
      IntegrationField(
        key: 'api_key',
        label: 'Personal Access Token',
        hint: 'pat...',
        obscure: true,
        helperText: 'From airtable.com/create/tokens → Create new token',
      ),
      IntegrationField(
        key: 'base_id',
        label: 'Base ID',
        hint: 'appXXXXXXXXXXXXXX',
        helperText: 'Found in the API documentation for your base',
      ),
    ],
  ),

  // ── CRM ───────────────────────────────────────────────
  IntegrationDef(
    id: 'hubspot',
    name: 'HubSpot',
    description: 'Manage contacts, deals, and pipelines. Auto-log AI conversations as CRM activities.',
    category: 'CRM',
    icon: Icons.hub_rounded,
    color: Color(0xFFFF7A59),
    capabilities: ['Create contacts', 'Log activities', 'Update deals', 'Send sequences'],
    fields: [
      IntegrationField(
        key: 'api_key',
        label: 'Private App Token',
        hint: 'pat-eu1-...',
        obscure: true,
        helperText: 'From HubSpot → Settings → Integrations → Private Apps',
      ),
      IntegrationField(
        key: 'portal_id',
        label: 'Hub ID (Portal ID)',
        hint: '12345678',
        keyboardType: TextInputType.number,
      ),
    ],
  ),

  IntegrationDef(
    id: 'salesforce',
    name: 'Salesforce',
    description: 'Connect to Salesforce to manage leads, opportunities, and customer data.',
    category: 'CRM',
    icon: Icons.cloud_rounded,
    color: Color(0xFF00A1E0),
    capabilities: ['Create leads', 'Update opportunities', 'Query records', 'Run flows'],
    fields: [
      IntegrationField(
        key: 'instance_url',
        label: 'Instance URL',
        hint: 'https://yourorg.salesforce.com',
        keyboardType: TextInputType.url,
      ),
      IntegrationField(
        key: 'client_id',
        label: 'Consumer Key',
        hint: 'Connected App Consumer Key',
        obscure: true,
      ),
      IntegrationField(
        key: 'client_secret',
        label: 'Consumer Secret',
        hint: 'Connected App Consumer Secret',
        obscure: true,
      ),
    ],
  ),

  // ── Developer ─────────────────────────────────────────
  IntegrationDef(
    id: 'github',
    name: 'GitHub',
    description: 'React to code events, create issues, and manage PRs automatically.',
    category: 'Developer',
    icon: Icons.code_rounded,
    color: Color(0xFF181717),
    capabilities: ['Create issues', 'Trigger on PR', 'Comment on commits', 'Manage repos'],
    fields: [
      IntegrationField(
        key: 'username',
        label: 'GitHub Username',
        hint: 'octocat',
      ),
      IntegrationField(
        key: 'token',
        label: 'Personal Access Token',
        hint: 'ghp_...',
        obscure: true,
        helperText: 'From GitHub → Settings → Developer settings → Personal access tokens',
      ),
      IntegrationField(
        key: 'repo',
        label: 'Default Repository',
        hint: 'username/repo-name',
      ),
    ],
  ),

  IntegrationDef(
    id: 'zapier',
    name: 'Zapier',
    description: 'Trigger Zapier workflows from SmartAssist or catch webhook events.',
    category: 'Developer',
    icon: Icons.electric_bolt_rounded,
    color: Color(0xFFFF4A00),
    capabilities: ['Trigger Zaps', 'Receive webhooks', 'Chain automations', '5000+ app support'],
    fields: [
      IntegrationField(
        key: 'webhook_url',
        label: 'Zapier Webhook URL',
        hint: 'https://hooks.zapier.com/hooks/catch/...',
        keyboardType: TextInputType.url,
        helperText: 'From Zapier → Create Zap → Trigger: Webhooks by Zapier → Catch Hook',
      ),
      IntegrationField(
        key: 'secret',
        label: 'Secret (optional)',
        hint: 'Optional shared secret for verification',
        obscure: true,
      ),
    ],
  ),
];