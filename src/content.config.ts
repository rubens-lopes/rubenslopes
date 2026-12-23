import { defineCollection } from 'astro:content'
import { glob } from 'astro/loaders'
import { z } from 'astro/zod'

const projects = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/projects' }),
  schema: z.object({
    projectSlug: z.string(),
    lang: z.enum(['en', 'pt-br']),
    cardTitle: z.string(),
    title: z.string(),
    year: z.string(),
    dateLabel: z.string(),
    summary: z.string(),
    tags: z.array(z.string()),
    externalUrl: z.url().optional(),
    repoUrl: z.url().optional(),
    order: z.number(),
  }),
})

export const collections = { projects }
