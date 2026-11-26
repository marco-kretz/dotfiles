"""Run with: python -m unittest discover -s tests"""

import os
from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class AgentSetupTest(unittest.TestCase):
    def test_links_preserve_harness_overrides_and_prune_only_owned_links(self):
        with tempfile.TemporaryDirectory() as directory:
            home = Path(directory)
            source = home / '.agents/skills'
            targets = [home / '.claude/skills', home / '.gemini/config/skills']
            for name in ('shared', 'override', 'local'):
                skill = source / name
                skill.mkdir(parents=True)
                (skill / 'SKILL.md').write_text('skill\n')
            for target in targets:
                target.mkdir(parents=True)
                (target / 'override').symlink_to(home / 'private/override')
                (target / 'foreign-dead').symlink_to(home / 'private/missing')
                (target / 'alias').symlink_to(source / 'other-missing')
                (target / 'retired').symlink_to(source / 'retired')
                (target / 'local').mkdir()
            command = ['bash', str(ROOT / 'link-agent-skills.sh')]
            environment = {**os.environ, 'HOME': str(home)}
            subprocess.run(command + ['--dry-run', '--prune'], env=environment, check=True, capture_output=True)
            for target in targets:
                self.assertFalse((target / 'shared').exists())
                self.assertTrue((target / 'retired').is_symlink())
                self.assertEqual((target / 'alias').readlink(), source / 'other-missing')
            for _ in range(2):
                subprocess.run(command + ['--prune'], env=environment, check=True, capture_output=True)
                for target in targets:
                    self.assertEqual((target / 'shared').readlink(), source / 'shared')
                    self.assertEqual((target / 'override').readlink(), home / 'private/override')
                    self.assertTrue((target / 'foreign-dead').is_symlink())
                    self.assertEqual((target / 'alias').readlink(), source / 'other-missing')
                    self.assertTrue((target / 'local').is_dir())
                    self.assertFalse((target / 'retired').is_symlink())

    def test_shared_skills(self):
        skills = ROOT / 'agents/.agents/skills'
        for skill in skills.glob('*/SKILL.md'):
            text = skill.read_text()
            self.assertTrue(text.startswith('---\n'), skill)
            frontmatter = text.split('---', 2)[1]
            self.assertIn('name:', frontmatter, skill)
            self.assertIn('description:', frontmatter, skill)
            fences = sum(line.startswith('```') for line in text.splitlines())
            self.assertEqual(fences % 2, 0, skill)
        shared_rules = (ROOT / 'agents/.agents/AGENTS.md').read_text()
        self.assertIn('ddev worktree <branch>', shared_rules)
        self.assertIn('Conventional Commits', shared_rules)

        claude_rules = (ROOT / 'claude-code/.claude/CLAUDE.md').read_text()
        self.assertIn('@~/.agents/AGENTS.md', claude_rules)

        agy_rules = (ROOT / 'antigravity/.gemini/config/AGENTS.md').read_text()
        self.assertIn('(~/.agents/AGENTS.md)', agy_rules)

if __name__ == '__main__':
    unittest.main()
